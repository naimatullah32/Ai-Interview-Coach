const express = require("express");
const upload = require("../middleware/upload");
const ctrl = require("../controllers/interview.controller");

const router = express.Router();

router.post("/start", ctrl.startInterview);
router.post("/:id/answer", upload.single("audio"), ctrl.submitAnswer);
router.post("/:id/finish", ctrl.finishInterview);
router.get("/history/:userId", ctrl.getHistory);
router.get("/:id", ctrl.getSession);

module.exports = router;