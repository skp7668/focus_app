import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import '../providers/timer_provider.dart';
import 'focus_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final timerProvider = context.watch<TimerProvider>();

    return Scaffold(
      backgroundColor: Colors.lightGreen[300],
      appBar: AppBar(
        backgroundColor: Colors.green[500],
        title: const Text(
          'Focus',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.ads_click, size: 100, color: Colors.indigo),
            const SizedBox(height: 20),
            const Text(
              'Adjust Your Focus',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // Focus Duration
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer),
                title: const Text('Focus Duration'),
                trailing: DropdownButton<int>(
                  value: timerProvider.focusDurationSeconds ~/ 60,
                  underline: const SizedBox(),
                  items: [1, 25, 30, 55, 60].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('$value min'),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    if (newValue != null) {
                      context.read<TimerProvider>().setFocusDuration(newValue);
                    }
                  },
                ),
              ),
            ),

            // Break Duration
            Card(
              child: ListTile(
                leading: const Icon(Icons.coffee),
                title: const Text('Break Duration'),
                trailing: DropdownButton<int>(
                  value: timerProvider.breakDurationSeconds ~/ 60,
                  underline: const SizedBox(),
                  items: [1, 5, 10].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('$value min'),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    if (newValue != null) {
                      context.read<TimerProvider>().setBreakDuration(newValue);
                    }
                  },
                ),
              ),
            ),

            // Sections
            Card(
              child: ListTile(
                leading: const Icon(Icons.repeat),
                title: const Text('Sessions (Cycles)'),
                trailing: DropdownButton<int>(
                  value: timerProvider.totalSections,
                  underline: const SizedBox(),
                  items: [1, 2, 3, 4, 5, 10].map((int value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text('$value'),
                    );
                  }).toList(),
                  onChanged: (int? newValue) {
                    if (newValue != null) {
                      context.read<TimerProvider>().setTotalSections(newValue);
                    }
                  },
                ),
              ),
            ),

            const SizedBox(height: 40),

            // On/Off Switch
            Card(
              color: timerProvider.isAppSwitchOn
                  ? Colors.blue.shade100
                  : Colors.white,
              child: SwitchListTile(
                title: const Text(
                  'Focus Mode',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Turn on to lock your phone and start focusing.',
                ),
                value: timerProvider.isAppSwitchOn,
                activeThumbColor: Colors.blueAccent,
                onChanged: (bool value) async {
                  if (value) {
                    final bool? isGranted = await const MethodChannel(
                      'com.example.focus/pinning',
                    ).invokeMethod<bool>('checkDndPermission');
                    if (isGranted == true) {
                      if (context.mounted) {
                        context.read<TimerProvider>().setIsAppSwitchOn(true);
                        context.read<TimerProvider>().startFocus(
                          isNewSession: true,
                        );
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FocusScreen(),
                          ),
                        );
                      }
                    } else {
                      if (context.mounted) {
                        context.read<TimerProvider>().setIsAppSwitchOn(false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Please grant 'Do Not Disturb' access to use Focus Mode.",
                            ),
                            duration: Duration(seconds: 4),
                          ),
                        );
                      }
                    }
                  } else {
                    context.read<TimerProvider>().setIsAppSwitchOn(false);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
