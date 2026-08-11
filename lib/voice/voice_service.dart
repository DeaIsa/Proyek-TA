import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool isListening = false;

  Future<bool> init() async {
    return await _speech.initialize(
      onError: (e) => print("Speech error: $e"),
      onStatus: (s) => print("Speech status: $s"),
    );
  }

  void startListening(Function(String text) onResult) {
    isListening = true;
    _speech.listen(
      localeId: 'id_ID',
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
      partialResults: true,
      cancelOnError: false,
      onResult: (val) {
        onResult(val.recognizedWords);
      },
    );
  }

  void stopListening() {
    isListening = false;
    _speech.stop();
  }
}