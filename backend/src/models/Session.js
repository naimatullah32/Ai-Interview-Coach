const mongoose = require("mongoose");

const turnSchema = new mongoose.Schema(
  {
    question: { type: String, required: true },
    answer: { type: String, default: "" },
    latencyMs: { type: Number, default: 0 },
  },
  { _id: false, timestamps: true }
);

const feedbackSchema = new mongoose.Schema(
  {
    overallScore: Number,
    communication: Number,
    technicalDepth: Number,
    structure: Number,
    confidence: Number,
    strengths: [String],
    improvements: [String],
    summary: String,
  },
  { _id: false }
);

const sessionSchema = new mongoose.Schema(
  {
    userId: { type: String, required: true, index: true },
    role: { type: String, required: true },
    level: {
      type: String,
      enum: ["Fresher", "Junior", "Mid", "Senior"],
      default: "Junior",
    },
    status: {
      type: String,
      enum: ["active", "completed", "abandoned"],
      default: "active",
    },
    turns: [turnSchema],
    feedback: feedbackSchema,
    completedAt: Date,
  },
  { timestamps: true }
);

module.exports = mongoose.model("Session", sessionSchema);