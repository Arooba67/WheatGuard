import 'package:flutter_tts/flutter_tts.dart';
import '../services/language_service.dart';

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();

  Future<void> speak(String text, AppLanguage language) async {
    String languageCode;
    switch (language) {
      case AppLanguage.urdu:
        languageCode = "ur-PK";
        break;
      case AppLanguage.punjabi:
        languageCode = "pa-PK";
        break;
      case AppLanguage.english:
      default:
        languageCode = "en-US";
        break;
    }

    await _flutterTts.setLanguage(languageCode);
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.speak(text);
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}
