import 'dart:math' as math;
import 'dart:typed_data';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/timer_models.dart';

class FeedbackService {
  final AudioPlayer _chimePlayer = AudioPlayer();
  final AudioPlayer _tickPlayer = AudioPlayer();
  final FlutterTts _tts = FlutterTts();

  final Map<ChimeTone, Uint8List> _chimeCache = {};
  Uint8List? _tickBuffer;
  bool _ttsInitialized = false;

  Future<void> init() async {
    try {
      for (final tone in ChimeTone.values) {
        _chimeCache[tone] = _synthesizeChimeWav(tone);
      }
      _tickBuffer = _synthesizeTickWav();
      await _tts.setSpeechRate(0.52);
      await _tts.setPitch(1.0);
      _ttsInitialized = true;
    } catch (_) {}
  }

  Future<void> playChime(bool muted, ChimeTone tone) async {
    if (muted) return;
    try {
      final bytes = _chimeCache[tone] ?? _synthesizeChimeWav(tone);
      _chimeCache[tone] = bytes;
      await _chimePlayer.stop();
      await _chimePlayer.play(BytesSource(bytes), volume: 0.9);
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.alert);
      } catch (_) {}
    }
  }

  Future<void> playCountdownTick(bool muted) async {
    if (muted) return;
    try {
      final bytes = _tickBuffer ?? _synthesizeTickWav();
      _tickBuffer = bytes;
      await _tickPlayer.stop();
      await _tickPlayer.play(BytesSource(bytes), volume: 0.65);
    } catch (_) {
      try {
        await SystemSound.play(SystemSoundType.click);
      } catch (_) {}
    }
  }

  Future<void> speakCue(String text, bool enabled) async {
    if (!enabled || text.trim().isEmpty) return;
    try {
      if (!_ttsInitialized) {
        await _tts.setSpeechRate(0.52);
        _ttsInitialized = true;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  Future<void> hapticLight() async {
    try {
      await HapticFeedback.lightImpact();
    } catch (_) {}
  }

  Future<void> hapticMedium() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {}
  }

  Future<void> hapticSelection() async {
    try {
      await HapticFeedback.selectionClick();
    } catch (_) {}
  }

  Future<void> hapticCompletion() async {
    try {
      await HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 90));
      await HapticFeedback.vibrate();
    } catch (_) {}
  }

  Uint8List _synthesizeChimeWav(ChimeTone tone) {
    const sampleRate = 22050;
    final freqs = switch (tone) {
      ChimeTone.digital => [880.0, 880.0, 1174.66],
      ChimeTone.marimba => [523.25, 659.25, 783.99, 1046.5],
      ChimeTone.bell => [587.33, 880.0, 1174.66],
    };
    const stepSec = 0.14;
    const noteDurSec = 0.42;
    final totalSec = (freqs.length - 1) * stepSec + noteDurSec + 0.05;
    final totalSamples = (sampleRate * totalSec).ceil();
    final samples = Int16List(totalSamples);

    for (var i = 0; i < freqs.length; i++) {
      final startSample = (i * stepSec * sampleRate).round();
      final lenSamples = (noteDurSec * sampleRate).round();
      final freq = freqs[i];
      final peakGain = tone == ChimeTone.digital ? 0.24 : 0.36;

      for (var n = 0; n < lenSamples && (startSample + n) < totalSamples; n++) {
        final t = n / sampleRate;
        final env = math.exp(-t * 7.2);
        final phase = 2.0 * math.pi * freq * t;
        final wave = tone == ChimeTone.digital
            ? (math.sin(phase) >= 0 ? 1.0 : -1.0)
            : math.sin(phase);
        final val = (wave * peakGain * env * 32767).round();
        final mixed = samples[startSample + n] + val;
        samples[startSample + n] = mixed.clamp(-32768, 32767);
      }
    }

    return _encodePcm16Wav(samples, sampleRate);
  }

  Uint8List _synthesizeTickWav() {
    const sampleRate = 22050;
    const durSec = 0.095;
    final totalSamples = (sampleRate * durSec).ceil();
    final samples = Int16List(totalSamples);
    const freq = 660.0;

    for (var n = 0; n < totalSamples; n++) {
      final t = n / sampleRate;
      final env = math.exp(-t * 32.0);
      final wave = math.sin(2.0 * math.pi * freq * t);
      samples[n] = (wave * 0.22 * env * 32767).round().clamp(-32768, 32767);
    }

    return _encodePcm16Wav(samples, sampleRate);
  }

  Uint8List _encodePcm16Wav(Int16List samples, int sampleRate) {
    final dataBytes = samples.length * 2;
    final byteData = ByteData(44 + dataBytes);

    void writeString(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        byteData.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    writeString(0, 'RIFF');
    byteData.setUint32(4, 36 + dataBytes, Endian.little);
    writeString(8, 'WAVE');
    writeString(12, 'fmt ');
    byteData.setUint32(16, 16, Endian.little);
    byteData.setUint16(20, 1, Endian.little);
    byteData.setUint16(22, 1, Endian.little);
    byteData.setUint32(24, sampleRate, Endian.little);
    byteData.setUint32(28, sampleRate * 2, Endian.little);
    byteData.setUint16(32, 2, Endian.little);
    byteData.setUint16(34, 16, Endian.little);
    writeString(36, 'data');
    byteData.setUint32(40, dataBytes, Endian.little);

    for (var i = 0; i < samples.length; i++) {
      byteData.setInt16(44 + i * 2, samples[i], Endian.little);
    }

    return byteData.buffer.asUint8List();
  }

  void dispose() {
    _chimePlayer.dispose();
    _tickPlayer.dispose();
  }
}
