# AI Interview Coach — Backend

Node.js/Express API that powers a voice-based mock interview app. Handles the full speech pipeline — transcription, interviewer reasoning, and speech synthesis — through Groq's LPU inference, and persists session transcripts and evaluations in MongoDB.

**Live API:** `https://your-app.onrender.com/api`

---

## Why this exists

Mock interview practice usually means either paying for a human coach or typing answers into a chatbot. Neither trains the thing that actually breaks in real interviews: speaking under pressure. This backend makes a spoken, turn-based interview loop fast enough to feel like a conversation — the round trip from "user stops speaking" to "interviewer starts speaking" averages **2–3 seconds**.

---

## Architecture

```
Flutter App
    │  multipart audio
    ▼
Express API ──────► Groq Whisper        (speech → text)
    │         ──────► Groq Llama 3.3      (next question / evaluation)
    │         ──────► Groq Orpheus TTS    (text → speech)
    ▼
MongoDB Atlas  (transcripts + feedback only)
```

The Groq API key never leaves the server. The Flutter client talks only to this API — an APK can be decompiled, so putting the key on-device would leak it to anyone who downloads the app.

### Audio is never stored

Uploaded audio is written to a temp file, transcribed, and deleted in a `finally` block on the same request. Only the resulting text reaches the database. This keeps the app off any storage bill and means a database leak exposes text, not someone's voice.

---

## Tech stack

| Layer | Choice |
|---|---|
| Runtime | Node.js + Express |
| Database | MongoDB Atlas (Mongoose) |
| Speech-to-text | `whisper-large-v3-turbo` |
| Reasoning | `llama-3.3-70b-versatile` |
| Text-to-speech | `canopylabs/orpheus-v1-english` |
| Uploads | Multer (disk storage, 25 MB cap) |
| Hosting | Render |

---

## Local setup

```bash
git clone https://github.com/yourname/interview-coach-backend.git
cd interview-coach-backend
npm install
```

Create `.env`:

```env
PORT=5000
MONGO_URI=mongodb+srv://user:pass@cluster.mongodb.net/interview_coach
GROQ_API_KEY=gsk_your_key_here
NODE_ENV=development
```

```bash
npm run dev
```

Verify: `GET http://localhost:5000/api/health`

> The Orpheus TTS model requires a one-time terms acceptance on your Groq account. If `/interview/start` returns `model_terms_required`, open the link in the error response and accept.

---

## API reference

All responses follow `{ success: boolean, data?: object, message?: string }`.

### `POST /api/interview/start`

Creates a session and returns the first question as text and audio.

```json
{
  "userId": "firebase_uid",
  "role": "Flutter Developer",
  "experienceLevel": "fresher",
  "totalQuestions": 5
}
```

Returns `sessionId`, `question`, `audioBase64`, `questionNumber`, `totalQuestions`, `isLastQuestion`.

`experienceLevel` is one of `fresher | junior | mid | senior`. `totalQuestions` is clamped server-side to 1–10.

### `POST /api/interview/:id/answer`

`multipart/form-data` with an `audio` field. Transcribes the answer, appends it to the session, and returns the next question — or signals the interview is over.

Returns `transcript`, `question` (null when finished), `audioBase64`, `questionNumber`, `isLastQuestion`.

### `POST /api/interview/:id/finish`

Sends the full transcript for evaluation and returns structured feedback:

```json
{
  "overallScore": 72,
  "communication": 78,
  "technicalDepth": 65,
  "structure": 70,
  "confidence": 74,
  "strengths": ["..."],
  "improvements": ["..."],
  "fillerWords": ["um", "basically"],
  "summary": "..."
}
```

Results are cached — calling this twice returns the stored evaluation rather than re-running the model.

### `GET /api/interview/history/:userId`

Last 30 completed sessions with role, level, score, and timestamp.

---

## Design decisions

**Structured output via `response_format: json_object`.** The evaluation endpoint needs parseable JSON, not prose. Constraining the model at the API level removes the usual class of "model wrapped its JSON in a markdown fence" parsing failures. A regex fallback still handles the edge case.

**TTS returned as base64, not a hosted file.** The audio is played once and discarded, so uploading it somewhere just to serve a URL adds latency and storage for no benefit. Cost: roughly 30% larger response payloads. If questions ever get long enough for that to hurt, streaming is the next step.

**Conversation history replayed on every turn.** The model is stateless, so each `/answer` call rebuilds the message array from stored turns. This is what lets the interviewer ask genuine follow-ups instead of running through a fixed question list.

**Answer counting is defensive.** The session's question limit is re-parsed and clamped on every turn rather than trusted from the stored document, and completion is determined by counting turns that actually have an answer. An off-by-one here means an interview that never ends.

---

## Deployment (Render)

1. MongoDB Atlas → Network Access → allow `0.0.0.0/0`
2. Render → New Web Service → connect the repo
3. Build: `npm install` · Start: `npm start`
4. Environment: `MONGO_URI`, `GROQ_API_KEY`, `NODE_ENV=production`

Don't set `PORT` — Render injects it.

On the free tier the service sleeps after 15 minutes idle; the first request afterwards takes 30–50 seconds.

---

## Project structure

```
src/
├── config/       db.js · groq.js
├── models/       Session.js
├── services/     groq.service.js      ← all three Groq calls
├── controllers/  interview.controller.js
├── routes/       interview.routes.js
├── middleware/   upload.js · errorHandler.js
└── app.js
server.js
```