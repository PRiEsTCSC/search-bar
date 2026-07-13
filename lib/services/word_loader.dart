import 'package:flutter/services.dart' show rootBundle;

/// Service responsible for loading and preprocessing the word dictionary
/// from the bundled assets file.
class WordLoader {
  /// Loads words from [assetPath], splitting by newlines, trimming,
  /// lowercasing, and filtering empty entries.
  ///
  /// Returns a sorted list of cleaned words.
  Future<List<String>> loadWords({String assetPath = 'assets/assets.txt'}) async {
    try {
      final String response = await rootBundle.loadString(assetPath);

      return response
          .split('\n')
          .map((w) => w.trim().toLowerCase())
          .where((w) => w.isNotEmpty)
          .toList();
    } catch (e) {
      throw WordLoaderException(
        'Failed to load word list from $assetPath: $e',
      );
    }
  }
}

/// Exception thrown when word loading fails.
class WordLoaderException implements Exception {
  final String message;
  const WordLoaderException(this.message);

  @override
  String toString() => 'WordLoaderException: $message';
}