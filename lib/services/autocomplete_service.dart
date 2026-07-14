import 'package:shared_preferences/shared_preferences.dart';
import 'trie.dart';
import 'word_loader.dart';

class AutocompleteService {
  final WordLoader _wordLoader = WordLoader();
  Trie? _trie;
  List<String> _allWords = [];
  bool _isLoaded = false;

  Future<void> loadDictionary() async {
    if (_isLoaded) return;
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getStringList('dictionary_words');

    if (cached != null && cached.isNotEmpty) {
      _allWords = cached;
    } else {
      _allWords = await _wordLoader.loadWords();
      await prefs.setStringList('dictionary_words', _allWords);
    }

    _trie = Trie.buildFromList(_allWords);
    _isLoaded = true;
  }

  List<String> getSuggestions(String query, {int limit = 5}) {
    if (_trie == null || query.length < 2) return [];
    return _trie!.searchPrefix(query.trim().toLowerCase(), limit: limit);
  }

  List<String> getAllWords() => _allWords;
}