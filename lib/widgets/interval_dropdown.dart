import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class IntervalDropdown extends StatelessWidget {
  const IntervalDropdown({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int> onChanged;

  String _labelFor(int seconds) {
    switch (seconds) {
      case 10:
        return '10 sec';
      case 30:
        return '30 sec';
      case 60:
        return '1 min';
      default:
        return seconds.toString();
    }
  }

  Future<void> _handleChanged(int? newValue) async {
    if (newValue == null) {
      return;
    }

    await HapticFeedback.selectionClick();
    onChanged(newValue);
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: value,
            dropdownColor: const Color(0xFF2D2D2D),
            iconEnabledColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            onChanged: _handleChanged,
            items: <DropdownMenuItem<int>>[
              DropdownMenuItem<int>(value: 10, child: Text(_labelFor(10))),
              DropdownMenuItem<int>(value: 30, child: Text(_labelFor(30))),
              DropdownMenuItem<int>(value: 60, child: Text(_labelFor(60))),
            ],
          ),
        ),
      ),
    );
  }
}
