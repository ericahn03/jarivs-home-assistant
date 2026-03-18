from TTS.api import TTS
from threading import Thread
import sounddevice as sd
import wave
import whisper
import os
import time
import numpy as np
import math
import sys
import requests
# from openai import OpenAI

sys.path.append('../')

import subprocess as sp
from MacVersion.device_control import device_control_voice
from watchDb import watchDb

default_name='Jarvis'
args=sys.argv[1:]

UI = False
global UItype

# function that outputs audio via sound device
def play_audio(file_path):
    with wave.open(file_path, "rb") as wf:
        output_stream = sd.OutputStream(samplerate=wf.getframerate(), channels=wf.getnchannels(), dtype="int16")
        output_stream.start()

        data = wf.readframes(1024)
        while data:
            audio_data = np.frombuffer(data, dtype="int16")
            output_stream.write(audio_data)
            data = wf.readframes(1024)

        output_stream.stop()
        output_stream.close()

def chunk_tts(n):
    chunk_trans.append([model.transcribe(f'MacVersion/temp_chunks/audio{n}.wav',fp16=False)['text'].lower(), False])

def listen():
    chunk_num = 0

    while not chunk_trans or chunk_trans[-1][0].find(name_lower) == -1 or chunk_trans[-1][1] == True:
        #chunk_trans[x][1] is whether a prompt has been answered, [x][0] is the text

        input_stream.start()

        frames = []
        for x in range(0, 300):
            data, overflow = input_stream.read(1024)
            if overflow:
                print("data was lost")
            frames.append(data.tobytes())

        input_stream.stop()

        # calculate dB level of the audio chunk = how loud the audio is
        chunk = b''.join(frames)
        if len(chunk) == 0:
            pass
        else:
            rms_value = np.sqrt(np.mean(np.square(np.frombuffer(chunk, dtype=np.int16))))
            if rms_value <= 0:
                dec = 0
            else:
                dec = 20 * math.log10(rms_value)

        print(dec)
        if dec > 20:
            wf = wave.open(f'MacVersion/temp_chunks/audio{chunk_num}.wav','wb')
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(44100)
            wf.writeframes(chunk)
            wf.close()
            print(f'wave audio written: audio{chunk_num}')

            t = Thread(target=chunk_tts, args=(chunk_num,))
            t.daemon = True
            t.start()

        chunk_num += 1

    chunk_trans[-1][1] = True
    phrase = ''.join(filter(lambda x: x.isalpha() or x.isdigit() or x.isspace(), chunk_trans[-1][0].strip()))
    return phrase[phrase.find(name_lower) + len(name) + 1:]

def get_response(prompt):

    #intel real sense depth camera
    # beta
    if prompt.find('video feed') != -1:
        if not UI: return 'UI disabled', None
        UItype = 'depth'
        return 'Video feed starting', 'MacVersion/clips/feed_start.wav'

    # route mapping

    # scan local network
    # beta
    if prompt.find('scan network') != -1:
        ip = sp.getoutput('ifconfig | grep "inet "').strip()[39:]
        return sp.getoutput(f'nmap {ip[:-2]}.0/24'), None
        #nmap software needs to be installed separately on your local device. i.e. brew install for mac
    
    # light
    if prompt.find('light') != -1:
        _, lightAction = device_control_voice(prompt)
        if lightAction == 'on':
            return 'turned on the light', 'MacVersion/clips/light_on.wav'
        elif lightAction == 'off':
            return 'turned off the light', 'MacVersion/clips/light_off.wav'
    
    #weather
    if prompt.find('weather') != -1:
        idx = max(prompt.find(' in '),prompt.find(' for '))
        if idx != -1:
            city_name = prompt[idx+4:].strip()
            # geocode = requests.get()
            weather = requests.get('http://api.openweathermap.org/data/2.5/weather?appid=' + os.environ['WEATHER']+'&units=imperial&q=' + city_name).json()
            if weather['cod'] == '200':
                print(weather)
                return 'It is currently '+ str(weather['main']['temp']) + ' degrees and ' + str(weather['weather'][0]['description']) + ' in '+ city_name, None
        return 'Couldn\'t identify city name, please try again', None

    # default LLM Response
    system_msg='You are a virtual assistant tasked with aiding the user. Please answer their prompts concisely.'
    response = client.chat.completions.create(
        model='gpt-3.5-turbo',
        messages=[{'role':'system','content':system_msg},{'role':'user','content':prompt}]
    )
    return response.choices[0].message.content, None

def execution(prompt,n):
    print('User:', prompt)
    play_audio('MacVersion/clips/computing.wav')

    response, audio_file = get_response(prompt)
    if not audio_file:
        tts.tts_to_file(text=response, speaker='p230', file_path=f'MacVersion/temp_chunks/custom_response{n}.wav')
        print(name + ':',response)
        play_audio(f'MacVersion/temp_chunks/custom_response{n}.wav')
    else:
        play_audio(audio_file)

def main():
    play_audio('MacVersion/clips/boot_intro.wav')
    play_audio('MacVersion/clips/system_booting.wav')

    global chunk_trans
    chunk_trans = []

    global name
    global name_lower
    if args:
        name = args[0]
    else:
        name = default_name
    name_lower = name.lower()

    global tts
    tts= TTS(model_name='tts_models/en/vctk/vits', gpu=False)
    global model
    model = whisper.load_model('tiny')
    # switched to tiny model for testing

    watchMongo = Thread(target=watchDb)
    watchMongo.daemon = True
    watchMongo.start()
    print('connected to database')

    # beta
    # global client
    global client
    client=OpenAI(api_key=os.environ['OPENAI'])

    print(name + ': system active')
    play_audio('MacVersion/clips/system_active.wav')

    # device starts listening
    samplerate = 44100
    channels = 1
    frames_per_buffer = 1024

    global input_stream
    input_stream = sd.InputStream(samplerate=samplerate, channels=channels, blocksize=frames_per_buffer, dtype='int16')
    time.sleep(0.1)

    UItype = "default"

    response_num = 0

    while True:
        prompt = listen()

        if prompt.find('shut down')!= -1 or prompt.find('shutdown')!= -1:
            print('User:',prompt) 
            break

        execution(prompt, response_num)
        response_num += 1

    print(name + ": shutting down")
    play_audio('MacVersion/clips/shutdown.wav')
    time.sleep(5)
    print('chunk trans = ', chunk_trans)
    
    files = os.listdir('MacVersion/temp_chunks')
    for file in files:
        file_path = os.path.join('MacVersion/temp_chunks',file)
        if os.path.isfile(file_path): os.remove(file_path)