import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LanguageDropdown extends StatelessWidget {
  const LanguageDropdown({super.key, required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  String _labelFor(String languageCode) {
    switch (languageCode) {
      case 'da-DK':
        return 'Dansk';
      default:
        return 'English';
    }
  }

  Future<void> _handleChanged(String? newValue) async {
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
          child: DropdownButton<String>(
            value: value,
            dropdownColor: const Color(0xFF2D2D2D),
            iconEnabledColor: Colors.white,
            style: const TextStyle(color: Colors.white),
            onChanged: _handleChanged,
            items: <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(value: 'en-US', child: Text(_labelFor('en-US'))),
              DropdownMenuItem<String>(value: 'da-DK', child: Text(_labelFor('da-DK'))),
            ],
          ),
        ),
      ),
    );
  }
}
