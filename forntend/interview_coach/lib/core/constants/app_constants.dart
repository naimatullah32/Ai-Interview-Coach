class AppConstants {
  /* ---------------- API ---------------- */

  /// Android emulator  -> http://10.0.2.2:5000/api
  /// iOS simulator     -> http://localhost:5000/api
  /// Real device       -> http://<YOUR_PC_LAN_IP>:5000/api  (e.g. 192.168.1.5)
  /// Deployed          -> https://your-app.onrender.com/api
  static const String baseUrl = 'http://localhost:5000/api';

  /* ---------------- Endpoints ---------------- */
  static const String startInterview = '/interview/start';
  static String submitAnswer(String id) => '/interview/$id/answer';
  static String finishInterview(String id) => '/interview/$id/finish';
  static String history(String userId) => '/interview/history/$userId';

  /* ---------------- Timeouts ---------------- */
  static const Duration connectTimeout = Duration(seconds: 20);
  static const Duration receiveTimeout = Duration(seconds: 90);
  static const Duration sendTimeout = Duration(seconds: 60);

  /* ---------------- Recording ---------------- */
  static const int minRecordSeconds = 5;
  static const int maxRecordSeconds = 120;
  static const int audioSampleRate = 16000; // Whisper is fine with 16kHz mono

  /* ---------------- Interview ---------------- */
  static const int defaultQuestionCount = 5;
  static const List<String> questionCountOptions = ['3', '5', '7'];

  static const List<String> experienceLevels = [
    'fresher',
    'junior',
    'mid',
    'senior',
  ];

  static const List<String> popularRoles = [
    'Flutter Developer',
    'Node.js Backend Developer',
    'MERN Stack Developer',
    'Mobile App Developer',
    'Full Stack Developer',
  ];

  /* ---------------- Copy ---------------- */
  static const String micPermissionDenied =
      'Microphone permission is required to record your answers.';
  static const String tooShortAnswer =
      'Speak a bit longer — at least 5 seconds.';
}