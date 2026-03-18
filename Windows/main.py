from TTS.api import TTS
from playsound import playsound
from threading import Thread
import pyaudio
import wave
import whisper
import os
from openai import OpenAI
import audioop
import math
import tkinter as tk
from Windows.get_feed import *
import re
import subprocess as sp
import requests
import json
from Windows.device_control import device_control_voice
from watchDb import watchDb

default_name='Jarvis'
args=sys.argv[1:]

UI=False

def name_tts(n):
    name_trans.append(''.join(filter(lambda x: x.isalpha() or x.isdigit() or x.isspace(),model.transcribe(f'Windows/temp_chunks/name_check{n}.wav',fp16=False,language='en')['text'].lower().strip())))

def prompt_tts():
    prompt_trans.append(''.join(filter(lambda x: x.isalpha() or x.isdigit() or x.isspace(),model.transcribe(f'Windows/temp_chunks/prompt.wav',fp16=False,language='en')['text'].lower().strip())))

def get_chunk(l):
    frames=[]
    for x in range(0,l):
        data=stream.read(1024)
        frames.append(data)
    chunk=b''.join(frames)
    return chunk,20*math.log10(audioop.rms(chunk,2))
        

def listen():
    chunk_num=0
    name_trans.clear()
    #wait for the name
    while not name_trans or name_trans[-1].find(name_lower)==-1:
        #if name_trans: print(name_trans[-1])
        chunk,dec=get_chunk(120)
        if dec>45:
            wf=wave.open(f'Windows/temp_chunks/name_check{chunk_num}.wav','wb')
            wf.setnchannels(1)
            wf.setsampwidth(p.get_sample_size(pyaudio.paInt16))
            wf.setframerate(44100)
            wf.writeframes(chunk)
            wf.close()
            t=Thread(target=name_tts, args=(chunk_num,))
            t.start()
        chunk_num+=1

    playsound(f'Windows/clips/start.wav')
    print()
    print('listening for prompt')

    #get the prompt
    prompt_chunks=[]
    while True:
        prompt_part,dec=get_chunk(120)
        if dec>45: prompt_chunks.append(prompt_part)
        elif prompt_chunks: 
            prompt_chunks.append(prompt_part) #get last bit of relevant audio
            break
    wf=wave.open(f'Windows/temp_chunks/prompt.wav','wb')
    wf.setnchannels(1)
    wf.setsampwidth(p.get_sample_size(pyaudio.paInt16))
    wf.setframerate(44100)
    wf.writeframes(b''.join(prompt_chunks))
    wf.close()
    prompt_tts()

    return prompt_trans[-1]

def get_response(prompt):
    #special cases not using LLM:

    #intel realsense depth camera live feed
    if prompt.find('video feed')!=-1: # only to turn on, need to add turn off
        if not UI: return 'UI disabled', None
        UItype='depth'
        return 'Video feed starting', 'Windows/clips/feed_start.wav'

    #info paragraph
    if prompt.find('tell me about yourself')!=-1:
        return 'My name is Jarvis, and I\'m your virtual assistant ... ', 'Windows/clips/intro.wav'

    playsound(f'Windows/clips/computing.wav')

    #route mapping

    #scan local network
    #re.findall('.+\..+$')
    if prompt.find('scan network')!=-1:
        ip=sp.getoutput('ipconfig | findstr /i "ipv4"').strip()[36:] #windows exclusive, ifconfig for other systems
        ip=ip[:-ip[::-1].index('.')]
        nmap_scan=sp.getoutput(f'nmap -sn {ip}0/24')
        #print(nmap_scan)
        return nmap_scan[nmap_scan.find('Nmap done:')+11:].strip(), None #more regex/response engineering required if wanting port scans


    #light
    if prompt.find('light') != -1:
        _, lightAction = device_control_voice(prompt)
        if lightAction == 'on':
            return 'turned on the light', 'Windows/clips/light_on.wav'
        elif lightAction == 'off':
            return 'turned off the light', 'Windows/clips/light_off.wav'

    #weather
    if prompt.find('weather')!=-1:
        idx=max(prompt.find(' in '),prompt.find(' for '))
        if idx!=-1:
            city_name=prompt[idx+4:].strip()
            weather=requests.get('http://api.openweathermap.org/data/2.5/weather?appid='+os.environ['WEATHER']+'&units=imperial&q='+city_name).json()
            if weather['cod']!='404':
                return 'It is currently '+str(weather['main']['temp'])+' degrees and '+str(weather['weather'][0]['description'])+' in '+city_name, None
        return 'Couldn\'t identify city name, please try again', None


    #default LLM response
    system_msg='You are a virtual assistant tasked with aiding the user. Please answer their prompts concisely.'
    response = client.chat.completions.create(
        model='gpt-3.5-turbo',
        messages=[{'role':'system','content':system_msg},{'role':'user','content':prompt}]
    )
    return response.choices[0].message.content,False

def respond(prompt,n):
    print('User:',prompt)

    response,audio_file=get_response(prompt)
    if not audio_file:
        tts.tts_to_file(text=response, speaker='p230', file_path=f'Windows/temp_chunks/custom_response{n}.wav')
        print(name+':',response)
        playsound(f'Windows/temp_chunks/custom_response{n}.wav')
    else:
        playsound(audio_file)

def main_backend():
    #voice authentication?

    response_num=0
    while True:
        prompt=listen()
        if prompt.find('shut down')!=-1 or prompt.find('shutdown')!=-1: 
            print('User:',prompt)
            break
        respond(prompt,response_num)
        response_num+=1

    print(name+': shutting down')
    playsound(f'Windows`/clips/shutdown.wav')
    print(prompt_trans)
    files=os.listdir('Windows/temp_chunks')
    try:
        for file in files:
            file_path=os.path.join('Windows/temp_chunks',file)
            if os.path.isfile(file_path): os.remove(file_path)
    except:
        sys.exit()

def main():
    playsound(f'Windows/clips/boot_intro.wav')
    playsound(f'Windows/clips/system booting.wav')

    global name_trans
    name_trans=[]
    global prompt_trans
    prompt_trans=[]

    global name
    global name_lower
    if args: name=args[0]
    else: name=default_name
    name_lower=name.lower()

    global tts
    tts = TTS(model_name='tts_models/en/vctk/vits', gpu=False)

    global model
    model=whisper.load_model('small')

    global p
    p=pyaudio.PyAudio()

    global stream
    stream=p.open(format=pyaudio.paInt16,channels=1,rate=44100,input=True,frames_per_buffer=1024)

    global client
    client=OpenAI(api_key=os.environ['OPENAI'])
    
    watchMongo = Thread(target=watchDb)
    watchMongo.daemon = True
    watchMongo.start()

    print()
    print()
    print(name+': system active')
    playsound(f'Windows/clips/system active.wav')

    UItype='default'
    if UI:
        t=Thread(target=main_backend)
        t.start()
        start_feed(t,UItype)
    else:
        main_backend()