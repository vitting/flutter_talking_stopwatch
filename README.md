# Talking Stopwatch

Talking Stopwatch is a Flutter app that combines a stopwatch with spoken time announcements.

## Features

- Stopwatch with hours, minutes, and seconds
- One circular control button for start and pause
- Long press the main button to reset
- Spoken time announcements at configurable intervals
- Interval selector in the top-left corner
- Language selector in the top-right corner
- English and Danish UI text
- Saves the selected language and interval between launches
- Haptic feedback on button and dropdown interaction

## How It Works

- Tap the main button once to start the stopwatch.
- Tap it again to pause.
- Long press it to reset the timer.
- Pick a spoken update interval from the top-left dropdown:
	- 10 sec
	- 30 sec
	- 1 min
- Pick the UI language from the top-right dropdown:
	- English
	- Dansk

## Speech

The app speaks the current elapsed time in the selected language.

## Voice / TTS

The app uses the `flutter_tts` package for text-to-speech.

## Persistence

The app remembers:

- Selected interval
- Selected language

## Requirements

- Flutter SDK
- Android emulator or Android device

## Run the App

```bash
flutter pub get
flutter run
```

## Project Structure

- `lib/main.dart` - app state and stopwatch logic
- `lib/widgets/stopwatch_screen_body.dart` - main screen layout
- `lib/widgets/circular_action_button.dart` - round start/pause button
- `lib/widgets/interval_dropdown.dart` - interval selector
- `lib/widgets/language_dropdown.dart` - language selector

## Notes

The app is configured with a black background and white text/buttons for a high-contrast look.
