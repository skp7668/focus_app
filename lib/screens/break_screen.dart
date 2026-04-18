import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/timer_provider.dart';
import 'home_screen.dart';
import 'focus_screen.dart';
import 'package:flutter/services.dart';

class BreakScreen extends StatefulWidget {
  const BreakScreen({super.key});

  @override
  State<BreakScreen> createState() => _BreakScreenState();
}

class _BreakScreenState extends State<BreakScreen> {
  static const platform = MethodChannel('com.example.focus/pinning');

  @override
  void initState() {
    super.initState();
    _stopScreenPinning();
  }

  Future<void> _stopScreenPinning() async {
    try {
       await platform.invokeMethod('stopPinning');
    } on PlatformException catch (e) {
       debugPrint("Failed to stop screen pinning: '${e.message}'.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();

    if (timerProvider.currentMode == TimerMode.idle) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      });
    } else if (timerProvider.currentMode == TimerMode.focus) {
      // Loop back to focus mode
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const FocusScreen()),
        );
      });
    }

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.green[800],
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Break Time',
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
                  'Relax and stretch. You earned it!',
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
