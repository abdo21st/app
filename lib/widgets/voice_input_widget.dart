import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class VoiceInputWidget extends StatefulWidget {
  final Function(String)? onVoiceRecorded;
  final Function(String)? onTextExtracted;

  const VoiceInputWidget({
    Key? key,
    this.onVoiceRecorded,
    this.onTextExtracted,
  }) : super(key: key);

  @override
  State<VoiceInputWidget> createState() => _VoiceInputWidgetState();
}

class _VoiceInputWidgetState extends State<VoiceInputWidget> {
  final SpeechToText _speechToText = SpeechToText();
  bool _isListening = false;
  bool _isAvailable = false;
  String _recognizedText = '';
  String _status = 'اضغط على الميكروفون للبدء';

  @override
  void initState() {
    super.initState();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    _isAvailable = await _speechToText.initialize(
      onStatus: (status) {
        setState(() {
          _status = status;
        });
      },
      onError: (error) {
        setState(() {
          _status = 'خطأ: ${error.errorMsg}';
        });
      },
    );

    if (!mounted) return;
    setState(() {});
  }

  Future<void> _startListening() async {
    // طلب إذن الميكروفون
    final permission = await Permission.microphone.request();
    if (permission != PermissionStatus.granted) {
      setState(() {
        _status = 'تم رفض إذن الميكروفون';
      });
      return;
    }

    if (_isAvailable && !_isListening) {
      setState(() {
        _isListening = true;
        _status = 'استمع...';
      });

      await _speechToText.listen(
        onResult: (result) {
          setState(() {
            _recognizedText = result.recognizedWords;
          });
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        localeId: 'ar_SA',
        onSoundLevelChange: (level) {
          // يمكن استخدام مستوى الصوت لإظهار مؤشر بصري
        },
      );
    }
  }

  Future<void> _stopListening() async {
    if (_isListening) {
      await _speechToText.stop();
      setState(() {
        _isListening = false;
        _status = 'تم التوقف';
      });

      if (_recognizedText.isNotEmpty) {
        widget.onTextExtracted?.call(_recognizedText);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'الإدخال الصوتي',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (!_isAvailable)
              const Text(
                'خدمة التعرف على الكلام غير متاحة',
                style: TextStyle(color: Colors.red),
              )
            else ...[
              _buildVoiceControls(),
              const SizedBox(height: 16),
              _buildRecognizedText(),
              const SizedBox(height: 16),
              _buildStatus(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildVoiceControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        GestureDetector(
          onTapDown: (_) => _startListening(),
          onTapUp: (_) => _stopListening(),
          onTapCancel: () => _stopListening(),
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _isListening ? Colors.red : Colors.blue,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (_isListening ? Colors.red : Colors.blue).withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              _isListening ? FontAwesomeIcons.stop : FontAwesomeIcons.microphone,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecognizedText() {
    if (_recognizedText.isEmpty) {
      return const Text(
        'سيظهر النص المُعرّف هنا...',
        style: TextStyle(
          color: Colors.grey,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Text(
        _recognizedText,
        style: const TextStyle(fontSize: 16),
      ),
    );
  }

  Widget _buildStatus() {
    return Row(
      children: [
        Icon(
          _isListening ? FontAwesomeIcons.circle : FontAwesomeIcons.circleDot,
          color: _isListening ? Colors.red : Colors.green,
          size: 12,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _status,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
        ),
      ],
    );
  }
}

