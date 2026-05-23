import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'widgets/stopwatch_screen_body.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(primary: Colors.white, secondary: Colors.white),
        useMaterial3: true,
      ),
      home: const StopwatchScreen(),
    );
  }
}

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({super.key});

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  static const String _intervalPreferenceKey = 'selectedIntervalSeconds';
  static const String _languagePreferenceKey = 'selectedLanguageCode';

  final FlutterTts _flutterTts = FlutterTts();
  final Stopwatch _stopwatch = Stopwatch();

  Timer? _uiTimer;
  bool _isPaused = false;
  bool _isRunning = false;
  Duration _displayedElapsed = Duration.zero;
  Duration _lastSpokenBucket = Duration.zero;
  int _intervalSeconds = 10;
  String _languageCode = 'en-US';

  @override
  void initState() {
    super.initState();
    unawaited(_restorePreferences());
    _uiTimer = Timer.periodic(const Duration(milliseconds: 200), (_) {
      if (!mounted) {
        return;
      }

      final elapsed = _stopwatch.elapsed;
      if (elapsed != _displayedElapsed) {
        setState(() {
          _displayedElapsed = elapsed;
        });
      }

      if (!_isRunning) {
        return;
      }

      final currentBucketSeconds = elapsed.inSeconds - (elapsed.inSeconds % _intervalSeconds);
      if (currentBucketSeconds <= 0) {
        return;
      }

      final currentBucket = Duration(seconds: currentBucketSeconds);
      if (currentBucket <= _lastSpokenBucket) {
        return;
      }

      _lastSpokenBucket = currentBucket;
      unawaited(_speakElapsed(elapsed));
    });
  }

  Future<void> _configureTts() async {
    await _flutterTts.setSpeechRate(0.48);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.awaitSpeakCompletion(true);
    await _flutterTts.setLanguage(_languageCode);
  }

  Future<void> _restorePreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedInterval = prefs.getInt(_intervalPreferenceKey);
    final savedLanguage = prefs.getString(_languagePreferenceKey);

    if (!mounted) {
      return;
    }

    setState(() {
      if (savedInterval != null) {
        _intervalSeconds = savedInterval;
      }

      if (savedLanguage != null) {
        _languageCode = savedLanguage;
      }
    });

    await _configureTts();
  }

  Future<void> _speakElapsed(Duration duration) async {
    final phrase = _buildSpokenPhrase(duration);
    await _flutterTts.stop();
    await _flutterTts.setLanguage(_languageCode);
    await _flutterTts.speak(phrase);
  }

  Future<void> _speakAction(String phrase) async {
    await _flutterTts.stop();
    await _flutterTts.setLanguage(_languageCode);
    await _flutterTts.speak(phrase);
  }

  Future<void> _actionHaptic() async {
    await HapticFeedback.mediumImpact();
  }

  String _buildSpokenPhrase(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (_languageCode == 'da-DK') {
      return _formatDanish(hours, minutes, seconds);
    }

    return _formatEnglish(hours, minutes, seconds);
  }

  String _formatEnglish(int hours, int minutes, int seconds) {
    final parts = <String>[];

    if (hours > 0) {
      parts.add('$hours hour${hours == 1 ? '' : 's'}');
    }

    if (minutes > 0) {
      parts.add('$minutes minute${minutes == 1 ? '' : 's'}');
    }

    if (seconds > 0 || parts.isEmpty) {
      parts.add('$seconds second${seconds == 1 ? '' : 's'}');
    }

    return parts.join(' ');
  }

  String _formatDanish(int hours, int minutes, int seconds) {
    final parts = <String>[];

    if (hours > 0) {
      parts.add('$hours time${hours == 1 ? '' : 'r'}');
    }

    if (minutes > 0) {
      parts.add('$minutes minut${minutes == 1 ? '' : 'ter'}');
    }

    if (seconds > 0 || parts.isEmpty) {
      parts.add('$seconds sekund${seconds == 1 ? '' : 'er'}');
    }

    return parts.join(' ');
  }

  Future<void> _reset() async {
    await _actionHaptic();
    await _flutterTts.stop();
    _stopwatch
      ..stop()
      ..reset();

    setState(() {
      _isRunning = false;
      _isPaused = false;
      _displayedElapsed = Duration.zero;
      _lastSpokenBucket = Duration.zero;
    });

    await _speakAction('reset');
  }

  Future<void> _toggleRunPause() async {
    await _actionHaptic();

    if (_stopwatch.isRunning) {
      _stopwatch.stop();

      await _flutterTts.stop();

      setState(() {
        _isRunning = false;
        _isPaused = true;
      });

      await _speakAction('pause');
      return;
    }

    if (!_stopwatch.isRunning) {
      _stopwatch.start();
    }

    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    await _speakAction('start');
  }

  void _setInterval(int seconds) {
    setState(() {
      _intervalSeconds = seconds;
      _lastSpokenBucket = Duration.zero;
    });

    unawaited(_saveInterval(seconds));
  }

  Future<void> _setLanguage(String languageCode) async {
    setState(() {
      _languageCode = languageCode;
    });
    await _saveLanguage(languageCode);
    await _flutterTts.setLanguage(languageCode);
  }

  Future<void> _saveInterval(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_intervalPreferenceKey, seconds);
  }

  Future<void> _saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languagePreferenceKey, languageCode);
  }

  bool get _isDanish => _languageCode == 'da-DK';

  String _uiText({required String english, required String danish}) {
    return _isDanish ? danish : english;
  }

  String _statusText() {
    if (_isRunning) {
      return _uiText(english: 'Running', danish: 'Kører');
    }

    if (_isPaused) {
      return _uiText(english: 'Paused', danish: 'Pauset');
    }

    return _uiText(english: 'Stopped', danish: 'Stoppet');
  }

  IconData _actionButtonIcon() {
    return _stopwatch.isRunning ? Icons.pause : Icons.play_arrow;
  }

  String _formatTime(Duration duration) {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
  }

  @override
  void dispose() {
    _uiTimer?.cancel();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StopwatchScreenBody(
        elapsedText: _formatTime(_displayedElapsed),
        statusText: _statusText(),
        actionIcon: _actionButtonIcon(),
        intervalSeconds: _intervalSeconds,
        languageCode: _languageCode,
        onIntervalChanged: _setInterval,
        onLanguageChanged: (String value) => unawaited(_setLanguage(value)),
        onActionPressed: () => unawaited(_toggleRunPause()),
        onActionLongPress: () => unawaited(_reset()),
      ),
    );
  }
}
