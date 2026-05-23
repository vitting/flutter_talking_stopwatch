import 'package:flutter/material.dart';

import 'circular_action_button.dart';
import 'interval_dropdown.dart';
import 'language_dropdown.dart';

class StopwatchScreenBody extends StatelessWidget {
  const StopwatchScreenBody({
    super.key,
    required this.elapsedText,
    required this.statusText,
    required this.actionIcon,
    required this.intervalSeconds,
    required this.languageCode,
    required this.onIntervalChanged,
    required this.onLanguageChanged,
    required this.onActionPressed,
    required this.onActionLongPress,
  });

  final String elapsedText;
  final String statusText;
  final IconData actionIcon;
  final int intervalSeconds;
  final String languageCode;
  final ValueChanged<int> onIntervalChanged;
  final ValueChanged<String> onLanguageChanged;
  final VoidCallback onActionPressed;
  final VoidCallback onActionLongPress;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                IntervalDropdown(value: intervalSeconds, onChanged: onIntervalChanged),
                const Spacer(),
                LanguageDropdown(value: languageCode, onChanged: onLanguageChanged),
              ],
            ),
            const Spacer(),
            Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      elapsedText,
                      style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w700, letterSpacing: 2, color: Colors.white),
                    ),
                    const SizedBox(height: 12),
                    Text(statusText, style: const TextStyle(fontSize: 18, color: Colors.white70)),
                    const SizedBox(height: 32),
                    CircularActionButton(icon: actionIcon, onPressed: onActionPressed, onLongPress: onActionLongPress),
                  ],
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
