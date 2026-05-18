import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';

class VoiceAssistant extends StatefulWidget {
  @override
  _VoiceAssistantState createState() => _VoiceAssistantState();
}

class _VoiceAssistantState extends State<VoiceAssistant> {
  final GoogleTranslator translator = GoogleTranslator();
  final FlutterTts flutterTts = FlutterTts();
  final TextEditingController _controller = TextEditingController();

  String sourceLang = 'hi'; 
  String targetLang = 'en'; 
  String translatedText = "";
  List<Map<String, String>> history = [];

  // Updated Language Map with specific Regional Locales for TTS [cite: 2026-04-20]
  final Map<String, Map<String, String>> langConfig = {
    'en': {'name': 'English', 'locale': 'en-US'},
    'hi': {'name': 'Hindi', 'locale': 'hi-IN'},
    'bn': {'name': 'Bengali', 'locale': 'bn-IN'},
    'mr': {'name': 'Marathi', 'locale': 'mr-IN'},
    'te': {'name': 'Telugu', 'locale': 'te-IN'},
    'ta': {'name': 'Tamil', 'locale': 'ta-IN'},
    'gu': {'name': 'Gujarati', 'locale': 'gu-IN'},
    'kn': {'name': 'Kannada', 'locale': 'kn-IN'},
    'ml': {'name': 'Malayalam', 'locale': 'ml-IN'},
    'ur': {'name': 'Urdu', 'locale': 'ur-PK'},
    'or': {'name': 'Odia', 'locale': 'or-IN'},
  };

  final Map<String, List<String>> keyboardLayouts = {
    'en': "QWERTYUIOPASDFGHJKLZXCVBNM ".split(''),
    'hi': "अआइईउऊऋएऐओऔकखगघङचछजझञटठडढणतथदधनपफबभमयरलवशषसह ".split(''),
    'bn': "অআইঈউঊঋএঐওঔকখগঘঙচছজঝঞটঠডঢণতথদধনপফবভমযরলবশষসহ ".split(''),
    'mr': "अआइईउऊऋएऐओऔकखगघङचछजझञटठडढणतथদধনপফबभमयरलवशषसहळ ".split(''),
    'te': "అఆఇఈఉఊఋఎఏఐఒఓఔకఖగఘఙచఛజఝఞటఠడఢణతథదధనపఫబభమయరలవశషసహ ".split(''),
    'ta': "அஆஇஈஉஊஎஏஐஒஓஔகஙசஞடணதநபமயரலவழளறன ".split(''),
    'gu': "અઆઇઈઉઊઋએઐઓઔકખગઘઙચછજઝઞટઠડઢણતથદધનપફબભમયરલવશષસહ ".split(''),
    'kn': "ಅಆಇಈಉಊಋಎಏಐಒಓಔಕಖಗಘಙಚಛಜಝಞಟಠಡಢಣತಥದಧನಪಫಬಭಮಯರಲವಶಷಸಹ ".split(''),
    'ur': "ابپتٹثجچحخدڈذرڑزژسشصضطظعغفقکگلمنوہھءیے ".split(''),
    'or': "ଅଆଇଈଉଊଋଏଐଓഝକଖଗଘଙଚଛଜଝଞଟଠଡଢଣତଥଦଧନପଫବଭମଯରଲବଶଷସହ ".split(''),
    'ml': "അആഇഈഉഊഋഎഏഐഒഓഔകഖഗഘങചഛಜഝഞടഠഡഢണതഥದಧനപഫബഭമയರലവശഷസഹ ".split(''),
  };

  void translateAndSpeak() async {
    if (_controller.text.isEmpty) return;
    
    var translation = await translator.translate(
      _controller.text, 
      from: sourceLang, 
      to: targetLang
    );

    setState(() {
      translatedText = translation.text;
      history.insert(0, {
        'original': _controller.text, 
        'translated': translatedText,
        'targetName': langConfig[targetLang]!['name']!
      });
    });

    // CRITICAL: Using the full Locale Code for Speaking [cite: 2026-04-20]
    await flutterTts.setLanguage(langConfig[targetLang]!['locale']!);
    await flutterTts.speak(translatedText);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text("Global Assist"), backgroundColor: Colors.teal),
      body: Column(
        children: [
          // 1. Translation Dashboard
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _dropdown(sourceLang, (v) => setState(() => sourceLang = v!)),
                    Icon(Icons.compare_arrows, color: Colors.teal),
                    _dropdown(targetLang, (v) => setState(() => targetLang = v!)),
                  ],
                ),
                SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  readOnly: true,
                  decoration: InputDecoration(
                    hintText: "Typed text will appear here...",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    filled: true, fillColor: Colors.grey[50]
                  ),
                ),
                if (translatedText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(translatedText, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.teal)),
                  ),
              ],
            ),
          ),

          // 2. Recent Translations List
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text("Recent Translations", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey[600])),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: history.length,
                    itemBuilder: (context, i) => ListTile(
                      dense: true,
                      title: Text(history[i]['translated']!),
                      subtitle: Text("${history[i]['original']} (${history[i]['targetName']})"),
                      trailing: Icon(Icons.volume_up, size: 18),
                      onTap: () async {
                        await flutterTts.setLanguage(langConfig[targetLang]!['locale']!);
                        flutterTts.speak(history[i]['translated']!);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 3. The "Usual Size" Compact Keyboard [cite: 2026-04-20]
          Container(
            padding: EdgeInsets.fromLTRB(4, 4, 4, 15),
            color: Colors.grey[200],
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  height: 180, // Even smaller height to mimic real keyboard
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 12, // More columns = smaller keys
                      mainAxisSpacing: 3, crossAxisSpacing: 3,
                      childAspectRatio: 0.7, // Rectangular keys
                    ),
                    itemCount: (keyboardLayouts[sourceLang]?.length ?? 0) + 1,
                    itemBuilder: (context, i) {
                      if (i == keyboardLayouts[sourceLang]!.length) {
                        return _key(Icons.backspace, () => setState(() {
                          if(_controller.text.isNotEmpty) _controller.text = _controller.text.substring(0, _controller.text.length -1);
                        }), color: Colors.orange[100]);
                      }
                      String key = keyboardLayouts[sourceLang]![i];
                      return _key(key == " " ? "SPACE" : key, () => setState(() => _controller.text += key));
                    },
                  ),
                ),
                SizedBox(height: 8),
                ElevatedButton(
                  onPressed: translateAndSpeak,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, minimumSize: Size(double.infinity, 40)),
                  child: Text("SPEAK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _key(dynamic val, VoidCallback onTap, {Color? color}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: color ?? Colors.white, borderRadius: BorderRadius.circular(4)),
        alignment: Alignment.center,
        child: val is IconData ? Icon(val, size: 14) : Text(val, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ),
    );
  }

  Widget _dropdown(String val, Function(String?) onChg) {
    return DropdownButton<String>(
      value: val, onChanged: onChg, underline: SizedBox(),
      items: langConfig.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value['name']!, style: TextStyle(fontSize: 14)))).toList(),
    );
  }
}