# Jarvis

## Project Idea

The idea is to create a product similar to preexisting Smart Home managers and virtual assistants but with one major distinction: your data isn’t being collected and sold to advertisers. As a user, you can speak to your virtual assistant Jarvis, and it will respond, doing its best to answer your queries. Jarvis can also manage various smart devices throughout your home without you ever having to touch a keyboard. The entire system will be customizable including the voice and the name of the virtual assistant, named Jarvis by default. All of the settings can be changed through voice commands or the mobile app.

## Tools and Technologies

For Speech-to-text we will be using Whisper from OpenAI. The text generated from Whisper will be used as the prompt. That prompt will then be passed into our LLM. Currently, it is running on GPT 3.5-Turbo, but we are considering using a free offline alternative. The LLM returns a response that is then converted back into speech using Coqui-TTS. If the prompt meets certain criteria or requires extra work the LLM isn’t capable of, then instead of being sent to the LLM, a separate function will handle the response. An example of this would be turning on or off a smart light. Tools will be added as we complete new features, mainly adding to the assistant's smart home aspect. 

For the UI, Tkinter is used for the home base, and Figma+Sigma on ios. Python is the language used for the home base, and Swift for the ios app development. JavaScript makes a guest appearance to set up the websocket for information transfer between your phone and home base.
