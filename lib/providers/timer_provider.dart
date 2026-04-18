import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

enum TimerMode {
  idle,
  focus,
  breakMode,
}

class TimerProvider with ChangeNotifier {
  int focusDurationSeconds = 30 * 60;
  int breakDurationSeconds = 5 * 60;
  int totalSections = 1;

  bool isAppSwitchOn = false;
  int currentSection = 1;

  TimerMode _currentMode = TimerMode.idle;
  int _remainingSeconds = 0;
  Timer? _timer;

  TimerMode get currentMode => _currentMode;
  int get remainingSeconds => _remainingSeconds;

  String get formattedTime {
    final int minutes = _remainingSeconds ~/ 60;
    final int seconds = _remainingSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void setIsAppSwitchOn(bool value) {
    isAppSwitchOn = value;
    notifyListeners();
  }

  void setFocusDuration(int minutes) {
    focusDurationSeconds = minutes * 60;
    notifyListeners();
  }

  void setBreakDuration(int minutes) {
    breakDurationSeconds = minutes * 60;
    notifyListeners();
  }

  void setTotalSections(int sections) {
    totalSections = sections;
    notifyListeners();
  }

  void startFocus({bool isNewSession = false}) {
    if (isNewSession) currentSection = 1;
    _currentMode = TimerMode.focus;
    _remainingSeconds = focusDurationSeconds;
    WakelockPlus.enable();
    _startTimer();
    notifyListeners();
  }

  void startBreak() {
    _currentMode = TimerMode.breakMode;
    _remainingSeconds = breakDurationSeconds;
    WakelockPlus.disable();
    _startTimer();
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    FlutterRingtonePlayer().stop();
    _currentMode = TimerMode.idle;
    _remainingSeconds = 0;
    currentSection = 1;
    isAppSwitchOn = false;
    WakelockPlus.disable();
    notifyListeners();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        _remainingSeconds--;
        notifyListeners();
      } else {
        _timer?.cancel();
        FlutterRingtonePlayer().playAlarm(looping: true, asAlarm: true);
        Future.delayed(const Duration(seconds: 2), () {
          FlutterRingtonePlayer().stop();
        });
        if (_currentMode == TimerMode.focus) {
          startBreak();
        } else if (_currentMode == TimerMode.breakMode) {
          if (currentSection < totalSections) {
            currentSection++;
            startFocus();
          } else {
            stop();
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
