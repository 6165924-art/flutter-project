import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const DictionaryApp());
}

class DictionaryApp extends StatelessWidget {
  const DictionaryApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pocket Dictionary',
      debugShowCheckedModeBanner:
          false, // Removes the red "DEBUG" banner from the screen
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        brightness: Brightness.light,
      ),
      home: const DictionaryHomePage(),
    );
  }
}

class DictionaryHomePage extends StatefulWidget {
  const DictionaryHomePage({Key? key}) : super(key: key);

  @override
  State<DictionaryHomePage> createState() => _DictionaryHomePageState();
}

class _DictionaryHomePageState extends State<DictionaryHomePage> {
  final TextEditingController _controller = TextEditingController();
  String _wordTitle = '';
  List<dynamic> _definitions = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Function to fetch word definitions from the Dictionary API
  Future<void> searchWord(String word) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _definitions = [];
      _wordTitle = '';
    });

    final url = Uri.parse(
        'https://api.dictionaryapi.dev/api/v2/entries/en/${word.trim().toLowerCase()}');

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (data.isNotEmpty) {
          setState(() {
            _wordTitle = data[0]['word'];
            _definitions = data[0]['meanings'];
            _isLoading = false;
          });
        }
      } else if (response.statusCode == 404) {
        setState(() {
          _errorMessage = 'Word not found. Try another word.';
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = 'Server error. Please try again later.';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Digital English Dictionary'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input field for the word
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Enter an English word',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 12),

            // Search button
            ElevatedButton.icon(
              onPressed: () {
                if (_controller.text.isNotEmpty) {
                  searchWord(_controller.text);
                }
              },
              icon: const Icon(Icons.translate),
              label: const Text('Search Definition'),
              style: ElevatedButton.styleFrom(minimumSize: const Size(180, 45)),
            ),
            const SizedBox(height: 20),

            // Loading and error states
            if (_isLoading) const CircularProgressIndicator(),
            if (_errorMessage.isNotEmpty)
              Text(_errorMessage,
                  style: const TextStyle(color: Colors.red, fontSize: 16)),

            // Displayed word title
            if (_wordTitle.isNotEmpty) ...[
              Text(
                _wordTitle.toUpperCase(),
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo),
              ),
              const Divider(),
            ],

            // Result list of definitions
            Expanded(
              child: _definitions.isEmpty &&
                      !_isLoading &&
                      _errorMessage.isEmpty
                  ? const Center(
                      child: Text(
                        'Type a word above to see meanings.',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _definitions.length,
                      itemBuilder: (context, index) {
                        final meaning = _definitions[index];
                        final partOfSpeech = meaning['partOfSpeech'] ?? '';
                        final definitionText =
                            meaning['definitions'][0]['definition'] ?? '';

                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: Chip(
                              label: Text(partOfSpeech),
                              backgroundColor: Colors.indigo.withOpacity(0.1),
                            ),
                            title: Text(definitionText),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
