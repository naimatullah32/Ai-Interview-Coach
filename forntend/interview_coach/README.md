# AI Interview Coach — Flutter App

A voice-based mock interview app. You pick a role, an AI interviewer asks questions out loud, you answer by speaking, and at the end you get a scored breakdown of how you did.

Built with Clean Architecture and Bloc. No `setState` anywhere in the codebase — every piece of UI state, including the recording timer, flows through a Bloc or Cubit.

---

## Demo

*[Insert 60-second screen recording here — this matters more than any screenshot]*

| Home | Interview | Feedback |
|---|---|---|
| *"screenshot/Screenshot_2026-08-16-15-22-00-73_5b0378530a79037625d7c9791a159acf.jpg"* | *"screenshot/Screenshot_2026-08-16-15-22-04-79_5b0378530a79037625d7c9791a159acf.jpg"* | *"screenshot/Screenshot_2026-08-16-15-25-50-51_5b0378530a79037625d7c9791a159acf.jpg"* | "screenshot/Screenshot_2026-08-16-15-27-56-39_5b0378530a79037625d7c9791a159acf.jpg" | "screenshot/Screenshot_2026-08-16-15-28-18-19_5b0378530a79037625d7c9791a159acf.jpg"

---

## How it works

1. Sign in with Google
2. Pick a role, experience level, and question count
3. The interviewer speaks the first question
4. Tap the mic, answer out loud, tap to stop
5. Your answer is transcribed and the interviewer asks a real follow-up
6. After the last answer, you get a scored evaluation
7. Scores are tracked across sessions so you can see whether you're improving

The full round trip — you stop speaking, the next question starts playing — takes 2–3 seconds.

---

## Architecture

Clean Architecture, feature-first:

```
lib/
├── app/
│   ├── di/          GetIt registrations
│   └── routes/      route table + typed arguments
├── core/
│   ├── constants/   colors, config, copy
│   ├── theme/       dark theme
│   ├── network/     Dio client, error mapping
│   ├── error/       Failures + Exceptions
│   └── widgets/     shared UI primitives
├── services/        AudioService (record + playback)
└── features/
    ├── auth/        ┐
    ├── home/        │  each: data / domain / presentation
    ├── interview/   │
    └── profile/     ┘
```

Each feature splits into three layers:

- **domain** — entities and repository contracts. No Flutter imports, no packages.
- **data** — models (JSON), datasources (API calls), repository implementations that convert exceptions into typed `Failure`s.
- **presentation** — Bloc/Cubit and widgets. Only ever sees entities and failures.

The payoff: presentation code never touches a `DioException` or a `SocketException`. The repository layer catches everything and maps it to `NetworkFailure`, `ServerFailure`, or `AudioFailure`, so every Bloc handler is a clean `on Failure catch (f) → emit(errorMessage: f.message)`.

---

## The interview state machine

`InterviewBloc` drives the whole session through nine states:

```
initial → starting → speaking → ready → recording → processing ─┐
                        ▲                                       │
                        └───────────────────────────────────────┘
                                                        │
                                    (last answer) → generating → completed
```

Two things worth pointing out:

**The recording timer is an event, not a `setState`.** A `Timer.periodic` dispatches a `_RecordingTicked` event every second, which the Bloc folds into state. Emitting directly from a timer callback would be emitting outside a handler — Bloc forbids it, and for good reason.

**Async work is guarded against Bloc disposal.** Question playback is an `await` that can run for several seconds. If the user leaves the screen mid-playback, the Bloc closes and emitting afterwards throws. Every long await is followed by `if (emit.isDone) return;`.

---

## Tech stack

| Concern | Package |
|---|---|
| State management | `flutter_bloc` + `equatable` |
| Dependency injection | `get_it` |
| Networking | `dio` |
| Audio recording | `record` |
| Audio playback | `just_audio` |
| Auth | `firebase_auth` + `google_sign_in` |
| Charts | `fl_chart` |
| Typography | `google_fonts` |

Blocs are registered as factories so each screen gets a fresh instance; services and repositories are lazy singletons.

---

## Setup

```bash
git clone https://github.com/yourname/interview-coach-app.git
cd interview_coach
flutter pub get
```

### 1. Firebase

Auth is the only Firebase service used — no Firestore, no Storage, so this stays on the free tier permanently.

1. Create a project at [console.firebase.google.com](https://console.firebase.google.com)
2. Authentication → Sign-in method → enable **Google**
3. Register an Android app using the `applicationId` from `android/app/build.gradle.kts`
4. Add your debug SHA-1:
   ```bash
   cd android && ./gradlew signingReport
   ```
   Copy the `SHA1` under `Variant: debug`. **Without this, Google Sign-In fails with `ApiException: 10`.**
5. Download `google-services.json` *after* adding the fingerprint and place it in `android/app/`

### 2. Backend URL

In `lib/core/constants/app_constants.dart`:

```dart
static const String baseUrl = 'https://your-app.onrender.com/api';
```

For local development against a backend on your machine:

| Target | URL |
|---|---|
| Android emulator | `http://10.0.2.2:5000/api` |
| iOS simulator | `http://localhost:5000/api` |
| Physical device | `http://<your-LAN-IP>:5000/api` |

### 3. Run

```bash
flutter run
```

Requires `minSdk 23` — both `firebase_auth` and `record` need it.

---

## Privacy

Recorded audio is uploaded, transcribed, and deleted on the server within the same request. Only the transcript text is stored. The app holds no API keys — every model call goes through the backend.

---

## Known limitations

- Whisper pads audio shorter than 30 seconds with silence, so very brief answers transcribe less accurately. The UI enforces a 5-second minimum and prompts for longer answers.
- English only, following the TTS voice.
- No offline mode — every turn requires a round trip.

---

## Roadmap

- [ ] Streaming transcription for live captions while speaking
- [ ] Answer-level feedback instead of end-of-session only
- [ ] Resume an interrupted session
- [ ] Export a session report as PDF

---

## Related

Backend repo: [interview-coach-backend](https://github.com/yourname/interview-coach-backend)