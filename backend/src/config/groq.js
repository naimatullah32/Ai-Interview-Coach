const Groq = require("groq-sdk");

const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });

const MODELS = {
  STT: "whisper-large-v3-turbo",
  LLM: "llama-3.3-70b-versatile",
  TTS: "canopylabs/orpheus-v1-english",
  TTS_VOICE: "troy",
};

module.exports = { groq, MODELS };