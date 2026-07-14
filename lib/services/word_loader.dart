import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart' show compute;

class WordLoader {
  Future<List<String>> loadWords({String assetPath = 'assets/assets.txt'}) async {
    try {
      final String response = await rootBundle.loadString(assetPath);
      return await compute(_parseWords, response);
    } catch (e) {
      throw WordLoaderException('Failed to load word list from $assetPath: $e');
    }
  }

  static List<String> _parseWords(String response) {
    final words = response
        .split('\n')
        .map((w) => w.trim().toLowerCase())
        .where((w) => w.isNotEmpty)
        .toList();
    words.sort();
    return words;
  }
}

class WordLoaderException implements Exception {
  final String message;
  const WordLoaderException(this.message);
  @override
  String toString() => 'WordLoaderException: $message';
}