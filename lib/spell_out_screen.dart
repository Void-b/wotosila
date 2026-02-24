import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class SpellOutScreen extends StatefulWidget {
  const SpellOutScreen({super.key});

  @override
  State<SpellOutScreen> createState() => _SpellOutScreenState();
}

class _SpellOutScreenState extends State<SpellOutScreen> {
  final TextEditingController _textController = TextEditingController();
  late stt.SpeechToText _speech;
  bool _isListening = false;
  String _inputText = '';
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _focusNode.addListener(() {
      setState(() {});
    });
  }

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(
          onResult: (result) {
            setState(() {
              _inputText = result.recognizedWords;
              _textController.text = _textController.text + " "+ _inputText;
            });
            if (result.finalResult) {
              _isListening = false;
              _speech.stop();
            }
          },
        );
      }
    } else {
      _speech.stop();
      setState(() => _isListening = false);
    }
  }

  Widget _buildHandSigns(String text) {
    // Split the input text into words
    final words = text.split(' ');

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 40, // Space between letters
      runSpacing: 10,
      children: words.map((word) {
        // Create a container for each word
        return Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              shape: BoxShape.rectangle,
              // color: Colors.blue,
              border: Border.all(
                color: Colors.blueAccent, // Border color
                width: 1, // Border width
              ),
          ),
          padding: EdgeInsets.all(5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: word.split('').map((letter) {
              if (letter.contains(RegExp(r'[a-zA-Z]'))) {
                return Image.asset(
                  'assets/letters/${letter.toLowerCase()}.png',
                  width: 38,
                  height: 38,
                  errorBuilder: (context, error, stackTrace) {
                    print("Error loading image for letter: $letter");
                    return const SizedBox.shrink();
                  },
                );
              } else {
                return const SizedBox.shrink(); // Skip non-alphabetic characters
              }
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Spell Out'),
        backgroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Visual Representation of Hand Signs
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: _inputText.isEmpty
                    ? const Text(
                  'Type or speak to see hand signs',
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                )
                    : SingleChildScrollView(
                  child: _buildHandSigns(_inputText),
                ),
              ),
            ),
          ),

          // Input Section
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              shape: BoxShape.rectangle,
              // color: Colors.blue,
              border: Border.all(
                color: Colors.grey, // Border color
                width: 1, // Border width
              ),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Text Field for Typing
                Expanded(
                  child: TextField(
                    controller: _textController,
                    focusNode: _focusNode,
                    decoration: InputDecoration(
                      hintText: 'Type or speak a word...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.red, // Set the border color here
                          width: 2.0, // Set the border width here
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Colors.blue, // Set the border color when focused
                          width: 2.0, // Set the border width when focused
                        ),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _inputText = value;
                      });
                    },
                  ),
                ),
                SizedBox(
                  width: 10,
                ),
                // Microphone Button for Voice Input
                IconButton(
                  color: Colors.blue,
                  icon: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: _isListening ? Colors.blue : Colors.grey, size: 30,
                  ),
                  onPressed: _listen,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}