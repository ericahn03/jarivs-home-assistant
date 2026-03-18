import whisper
from TTS.api import TTS
from playsound import playsound

tts = TTS(model_name="tts_models/en/vctk/vits", gpu=False)
phrases=["I'm listening"]
for phrase in phrases:
    tts.tts_to_file(text=phrase, speaker='p230', file_path=f"a.wav")
    playsound(f'a.wav')

'''model=whisper.load_model("large")
result=model.transcribe("Recording.mp3", fp16=False)
print(result["text"])'''