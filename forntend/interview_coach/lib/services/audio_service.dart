import 'dart:convert';
import 'dart:io';

import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../core/constants/app_constants.dart';
import '../core/error/exceptions.dart';

class AudioService {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  /* ---------------- Permission ---------------- */
  Future<bool> hasPermission() async {
    final status = await Permission.microphone.request();
    return status.isGranted;
  }

  /* ---------------- Recording ---------------- */
  Future<String?> startRecording() async {
    if (!await hasPermission()) return null;

    final dir = await getTemporaryDirectory();
    final path =
        '${dir.path}/answer_${DateTime.now().millisecondsSinceEpoch}.m4a';

    await _recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.aacLc,
        sampleRate: AppConstants.audioSampleRate,
        numChannels: 1,
      ),
      path: path,
    );

    return path;
  }

  Future<String?> stopRecording() async {
    try {
      return await _recorder.stop();
    } catch (_) {
      throw AudioException('Could not save the recording.');
    }
  }

  Future<void> cancelRecording() async {
    try {
      await _recorder.cancel();
    } catch (_) {
      // already stopped — ignore
    }
  }

  Future<bool> get isRecording => _recorder.isRecording();

  Stream<Amplitude> amplitudeStream() =>
      _recorder.onAmplitudeChanged(const Duration(milliseconds: 200));

  /* ---------------- Playback ---------------- */

  /// API se aaya base64 audio temp file mein likh ke play karta hai.
  /// Playback poora hone par hi complete hota hai.
  Future<void> playBase64(String base64Audio) async {
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/question_${DateTime.now().millisecondsSinceEpoch}.wav',
    );

    try {
      await file.writeAsBytes(base64Decode(base64Audio));

      await _player.setFilePath(file.path);
      await _player.play();

      await _player.playerStateStream.firstWhere(
            (s) => s.processingState == ProcessingState.completed,
      );

      await _player.stop();
    } catch (_) {
      throw AudioException('Could not play the question audio.');
    } finally {
      if (await file.exists()) {
        file.delete().ignore();
      }
    }
  }

  Future<void> stopPlayback() async {
    try {
      await _player.stop();
    } catch (_) {
      // ignore
    }
  }

  /* ---------------- Cleanup ---------------- */
  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}