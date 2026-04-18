import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import 'break_screen.dart';
import 'package:flutter/services.dart';

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> {
  static const platform = MethodChannel('com.example.focus/pinning');

  @override
  void initState() {
    super.initState();
    _startScreenPinning();
  }

  Future<void> _startScreenPinning() async {
    try {
       await platform.invokeMethod('startPinning');
    } on PlatformException catch (e) {
       debugPrint("Failed to start screen pinning: '${e.message}'.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();

    if (timerProvider.currentMode == TimerMode.breakMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BreakScreen()),
        );
      });
    }

    // WillPopScope is deprecated but heavily used for this exact case. We can use PopScope for newer flutter versions.
    return PopScope(
      canPop: false, // Prevent back button
      child: Scaffold(
        backgroundColor: Colors.red[500],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Focus',
                style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Text(
                timerProvider.formattedTime,
                style: const TextStyle(fontSize: 80, color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 30),
                child: Text(
                  'Your phone is locked. Keep studying!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
