const fs = require("fs");
const { groq, MODELS } = require("../config/groq");

/* ---------------- 1. SPEECH TO TEXT ---------------- */
const transcribeAudio = async (filePath) => {
  const res = await groq.audio.transcriptions.create({
    file: fs.createReadStream(filePath),
    model: MODELS.STT,
    response_format: "json",
    language: "en",
    prompt: "This is a job interview answer. Technical terms may appear.",
  });
  return res.text?.trim() || "";
};

/* ---------------- 2. SYSTEM PROMPT ---------------- */
const buildInterviewerPrompt = (role, level, totalQuestions) => `
You are a professional technical interviewer conducting a mock interview.

CANDIDATE ROLE: ${role}
EXPERIENCE LEVEL: ${level}
TOTAL QUESTIONS: ${totalQuestions}

RULES:
- Ask ONE question at a time. Never ask multiple questions in a single turn.
- Keep each question under 40 words. It will be spoken aloud.
- Start with an intro question, then move deeper into technical topics.
- If an answer is vague or shallow, ask a natural follow-up instead of moving on.
- Stay in character. Never break role, never give feedback mid-interview.
- Do NOT number your questions or add labels like "Question 3:".
- Output ONLY the question text. No preamble, no markdown.
`.trim();

/* ---------------- 3. NEXT QUESTION ---------------- */
const getNextQuestion = async ({ role, level, totalQuestions, turns }) => {
  const messages = [
    { role: "system", content: buildInterviewerPrompt(role, level, totalQuestions) },
  ];

  turns.forEach((t) => {
    messages.push({ role: "assistant", content: t.question });
    if (t.answer) messages.push({ role: "user", content: t.answer });
  });

  if (turns.length === 0) {
    messages.push({ role: "user", content: "Please begin the interview." });
  }

  const res = await groq.chat.completions.create({
    model: MODELS.LLM,
    messages,
    temperature: 0.7,
    max_tokens: 150,
  });

  return res.choices[0].message.content.trim();
};

/* ---------------- 4. FINAL FEEDBACK (JSON) ---------------- */
const generateFeedback = async ({ role, level, turns }) => {
  const transcript = turns
    .map((t, i) => `Q${i + 1}: ${t.question}\nA${i + 1}: ${t.answer || "(no answer)"}`)
    .join("\n\n");

  const systemPrompt = `
You are an expert interview evaluator. Analyse the transcript and return feedback.

Return ONLY valid JSON. No markdown fences, no explanation, no extra text.

Schema:
{
  "overallScore": number (0-100),
  "communication": number (0-100),
  "technicalDepth": number (0-100),
  "structure": number (0-100),
  "confidence": number (0-100),
  "strengths": [string, string, string],
  "improvements": [string, string, string],
  "fillerWords": [string],
  "summary": string (max 60 words)
}

Be honest and specific. Reference actual answers. Avoid generic advice.
`.trim();

  const res = await groq.chat.completions.create({
    model: MODELS.LLM,
    messages: [
      { role: "system", content: systemPrompt },
      {
        role: "user",
        content: `Role: ${role}\nLevel: ${level}\n\nTRANSCRIPT:\n${transcript}`,
      },
    ],
    temperature: 0.3,
    max_tokens: 900,
    response_format: { type: "json_object" },
  });

  const raw = res.choices[0].message.content.trim();

  try {
    return JSON.parse(raw);
  } catch (e) {
    const cleaned = raw.replace(/```json|```/g, "").trim();
    return JSON.parse(cleaned);
  }
};

/* ---------------- 5. TEXT TO SPEECH ---------------- */
const textToSpeech = async (text) => {
  const res = await groq.audio.speech.create({
    model: MODELS.TTS,
    voice: MODELS.TTS_VOICE,
    input: text,
    response_format: "wav",
  });

  const buffer = Buffer.from(await res.arrayBuffer());
  return buffer.toString("base64");
};

module.exports = {
  transcribeAudio,
  getNextQuestion,
  generateFeedback,
  textToSpeech,
};