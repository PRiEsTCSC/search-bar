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

  /// Added [matchAnywhere] flag to support searching within the whole word.
  List<String> getSuggestions(
    String query, {
    int limit = 5,
    bool matchAnywhere = false,
  }) {
    if (_trie == null || query.length < 2) return [];
    
    final normalizedQuery = query.trim().toLowerCase();

    if (matchAnywhere) {
      // Lazy iterable: .take(limit) ensures we stop scanning the moment we find enough results.
      return _allWords
          .where((w) => w.contains(normalizedQuery))
          .take(limit)
          .toList();
    }

    // Default to strict prefix search using the Trie
    return _trie!.searchPrefix(normalizedQuery, limit: limit);
  }

  List<String> getAllWords() => _allWords;
}