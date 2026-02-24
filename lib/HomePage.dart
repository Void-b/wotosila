import 'package:flutter/material.dart';
import 'package:pulsator/pulsator.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:wotosila/spell_out_screen.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  @override
  void initState() {
    super.initState();
    _speech = SpeechToText();
  }

  late SpeechToText _speech;
  bool _isListening = false;
  String _text = 'Press the button and start speaking';
  String _assetPath = '';

  final Map<String, String> signLanguageMap = {
    'please': 'assets/please.gif',
    'thank you': 'assets/thank-you.gif',
    'yes': 'assets/yes.gif',
    'sorry': 'assets/sorry.gif',
    'no': 'assets/no.gif',
    'how are you': 'assets/how_are_you.gif',
    'nice to meet you': 'assets/nice_to_meet_you.gif',
    'cafeteria': 'assets/cafeteria.gif',
    'drink': 'assets/drink.gif',
    'never': 'assets/never.gif',
    'october': 'assets/october.gif',
    'ok': 'assets/ok.gif',
    'questions': 'assets/questions.gif',
    'uncle': 'assets/uncle.gif',
    'up': 'assets/up.gif',
  };

  void _listen() async {
    if (!_isListening) {
      bool available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (val) => setState(() {
          _text = val.recognizedWords;
          _updateSignLanguage(_text.toLowerCase());
        }));

      } else {
        // Handle the error if speech recognition is not available
        setState(() {
          _text = 'Speech recognition not available';
        });
      }
    } else {
      _speech.stop();
      setState(() => _isListening = false);
    }
  }

  void _updateSignLanguage(String spokenText) {
    if (signLanguageMap.containsKey(spokenText.toLowerCase())) {
      setState(() {
        _assetPath = signLanguageMap[spokenText.toLowerCase()]!;
      });
      return;
    }

    final words = spokenText.split(' ');
    for (String word in words) {
      if (signLanguageMap.containsKey(word.toLowerCase())) {
        setState(() {
          _assetPath = signLanguageMap[word.toLowerCase()]!;
        });
        return;
      }
    }

    setState(() {
      _assetPath = ''; // Default "not found" GIF
    });
    setState(() {_isListening = false;});
  }

  void _reset() {
    setState(() {
      _isListening = false;
      _text = 'Press the button and start speaking';
      _assetPath = '';
    });
    _speech.stop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('Wotosila'),
        backgroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.blue),
            onPressed: _reset,
          ),
        ],
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              margin: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "-$_text-",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
            Spacer(),
            SizedBox(height: 20),
            _assetPath.isNotEmpty
                ? Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Image.asset(_assetPath),
                )
                : Column(
              children: [
                Text('No matching sign language visual found'),
                Container(
                  padding: EdgeInsets.all(10),
                  margin: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: InkWell(
                    enableFeedback: true,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const SpellOutScreen()),
                      );
                    },
                    child: Text(
                      "Spell out with hand signs",
                      style: TextStyle(fontSize: 17, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            Spacer(),
            SizedBox(
              height: 200,
              width: 200,
              child: Pulsator(
                style: PulseStyle(color: _isListening ? Colors.blue : Colors.grey),
                count: 5,
                duration: Duration(seconds: 4),
                repeat: 0,
                startFromScratch: false,
                autoStart: true,
                fit: PulseFit.contain,
                child: InkWell(
                  onTap: _listen,
                  child: Icon(
                    _isListening ? Icons.mic : Icons.mic_none,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}