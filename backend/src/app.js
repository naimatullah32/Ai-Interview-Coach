const express = require("express");
const cors = require("cors");
const morgan = require("morgan");
const rateLimit = require("express-rate-limit");
const errorHandler = require("./middleware/errorHandler");

const app = express();

app.use(cors());
app.use(express.json());
app.use(morgan("dev"));

app.use(
  "/api",
  rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 100,
    message: { success: false, message: "Too many requests, try later." },
  })
);

app.get("/api/health", (req, res) => {
  res.json({ success: true, message: "Server is alive 🚀" });
});

// routes yahan aayenge (Step 2)
app.use("/api/interview", require("./routes/interview.routes"));

app.use(errorHandler);

module.exports = app;