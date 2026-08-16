const fs = require("fs");
const Session = require("../models/Session");
const {
  transcribeAudio,
  getNextQuestion,
  generateFeedback,
  textToSpeech,
} = require("../services/groq.service");

const safeUnlink = (p) => {
  fs.unlink(p, (err) => err && console.warn("cleanup failed:", err.message));
};

/** Clamp incoming question count to a sane range */
const parseQuestionCount = (value) => {
  const n = Number(value);
  if (!Number.isFinite(n)) return 5;
  return Math.min(Math.max(Math.round(n), 1), 10);
};

/* ---------- POST /api/interview/start ---------- */
exports.startInterview = async (req, res, next) => {
  try {
    console.log("📥 start body:", req.body);

    const { userId, role, experienceLevel = "fresher" } = req.body;

    if (!userId || !role) {
      return res
        .status(400)
        .json({ success: false, message: "userId and role are required" });
    }

    const totalQuestions = parseQuestionCount(req.body.totalQuestions);
    console.log(`✅ totalQuestions resolved to ${totalQuestions}`);

    const question = await getNextQuestion({
      role,
      level: experienceLevel,
      totalQuestions,
      turns: [],
    });

    const session = await Session.create({
      userId,
      role,
      experienceLevel,
      totalQuestions,
      turns: [{ question }],
    });

    const audioBase64 = await textToSpeech(question);

    res.status(201).json({
      success: true,
      data: {
        sessionId: session._id,
        question,
        audioBase64,
        questionNumber: 1,
        totalQuestions,
        isLastQuestion: totalQuestions === 1,
      },
    });
  } catch (err) {
    next(err);
  }
};

/* ---------- POST /api/interview/:id/answer ---------- */
exports.submitAnswer = async (req, res, next) => {
  const filePath = req.file?.path;
  try {
    if (!filePath) {
      return res
        .status(400)
        .json({ success: false, message: "Audio file is required" });
    }

    const session = await Session.findById(req.params.id);
    if (!session) {
      return res
        .status(404)
        .json({ success: false, message: "Session not found" });
    }
    if (session.status !== "active") {
      return res
        .status(400)
        .json({ success: false, message: "Session already completed" });
    }

    // 1. Transcribe
    const transcript = await transcribeAudio(filePath);

    // 2. Save answer into the current (last) turn
    const currentIndex = session.turns.length - 1;
    session.turns[currentIndex].answer = transcript;
    session.markModified("turns");

    // 3. Decide whether the interview is over
    const limit = parseQuestionCount(session.totalQuestions);
    const answeredCount = session.turns.filter(
      (t) => t.answer && t.answer.trim().length > 0
    ).length;
    const isLastQuestion = answeredCount >= limit;

    console.log(
      `📊 answered=${answeredCount} limit=${limit} last=${isLastQuestion}`
    );

    if (isLastQuestion) {
      await session.save();
      return res.json({
        success: true,
        data: {
          transcript,
          question: null,
          audioBase64: null,
          questionNumber: answeredCount,
          totalQuestions: limit,
          isLastQuestion: true,
        },
      });
    }

    // 4. Next question
    const question = await getNextQuestion({
      role: session.role,
      level: session.experienceLevel,
      totalQuestions: limit,
      turns: session.turns,
    });

    session.turns.push({ question });
    await session.save();

    const audioBase64 = await textToSpeech(question);

    res.json({
      success: true,
      data: {
        transcript,
        question,
        audioBase64,
        questionNumber: session.turns.length,
        totalQuestions: limit,
        isLastQuestion: false,
      },
    });
  } catch (err) {
    next(err);
  } finally {
    if (filePath) safeUnlink(filePath);
  }
};

/* ---------- POST /api/interview/:id/finish ---------- */
exports.finishInterview = async (req, res, next) => {
  try {
    const session = await Session.findById(req.params.id);
    if (!session) {
      return res
        .status(404)
        .json({ success: false, message: "Session not found" });
    }

    if (session.status === "completed" && session.feedback) {
      return res.json({
        success: true,
        data: { feedback: session.feedback, cached: true },
      });
    }

    const feedback = await generateFeedback({
      role: session.role,
      level: session.experienceLevel,
      turns: session.turns,
    });

    session.feedback = feedback;
    session.status = "completed";
    session.completedAt = new Date();
    await session.save();

    res.json({ success: true, data: { feedback, cached: false } });
  } catch (err) {
    next(err);
  }
};

/* ---------- GET /api/interview/history/:userId ---------- */
exports.getHistory = async (req, res, next) => {
  try {
    const sessions = await Session.find({
      userId: req.params.userId,
      status: "completed",
    })
      .select("role experienceLevel feedback.overallScore completedAt createdAt")
      .sort({ createdAt: -1 })
      .limit(30);

    res.json({ success: true, data: sessions });
  } catch (err) {
    next(err);
  }
};

/* ---------- GET /api/interview/:id ---------- */
exports.getSession = async (req, res, next) => {
  try {
    const session = await Session.findById(req.params.id);
    if (!session) {
      return res
        .status(404)
        .json({ success: false, message: "Session not found" });
    }
    res.json({ success: true, data: session });
  } catch (err) {
    next(err);
  }
};