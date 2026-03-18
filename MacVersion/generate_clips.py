import whisper
from TTS.api import TTS
from playsound import playsound

tts = TTS(model_name="tts_models/en/vctk/vits", gpu=False)
phrases=['Video feed starting']
for phrase in phrases:
    tts.tts_to_file(text=phrase, speaker='p230', file_path=f"clips/{phrase}.wav")
    playsound(f'clips/{phrase}.wav')

'''model=whisper.load_model("large")
result=model.transcribe("Recording.mp3", fp16=False)
print(result["text"])'''