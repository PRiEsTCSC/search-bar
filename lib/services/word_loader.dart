// import 'package:flutter/services.dart' show rootBundle;
// import 'package:flutter/foundation.dart' show compute;

// class WordLoader {
//   Future<List<String>> loadWords({String assetPath = 'assets/assets.txt'}) async {
//     try {
//       final String response = await rootBundle.loadString(assetPath);
//       return await compute(_parseWords, response);
//     } catch (e) {
//       throw WordLoaderException('Failed to load word list from $assetPath: $e');
//     }
//   }

//   static List<String> _parseWords(String response) {
//     final words = response
//         .split('\n')
//         .map((w) => w.trim().toLowerCase())
//         .where((w) => w.isNotEmpty)
//         .toList();
//     words.sort();
//     return words;
//   }
// }

// class WordLoaderException implements Exception {
//   final String message;
//   const WordLoaderException(this.message);
//   @override
//   String toString() => 'WordLoaderException: $message';
// }

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart' show compute;

class WordLoader {
  /// Loads, decompresses, and parses a gzipped dictionary file.
  ///
  /// The default asset path is configured to use the compressed gzip file.
  Future<List<String>> loadWords({
    String assetPath = 'assets/assets.txt.gz',
  }) async {
    try {
      // 1. Load the compressed binary data directly from assets
      final data = await rootBundle.load(assetPath);

      // Convert ByteData to Uint8List without copying the underlying buffer
      final Uint8List bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );

      // 2. Offload decompression and parsing to a background isolate (thread).
      // This ensures the main UI thread remains completely smooth.
      return await compute(_decompressAndParse, bytes);
    } catch (e) {
      throw WordLoaderException('Failed to load word list from $assetPath: $e');
    }
  }

  /// Runs completely in a separate background thread (Isolate)
  static List<String> _decompressAndParse(Uint8List compressedBytes) {
    // 1. Decompress the gzip bytes
    final List<int> decompressedBytes = gzip.decode(compressedBytes);

    // 2. Decode bytes to a clean UTF-8 string
    final String decodedString = utf8.decode(decompressedBytes);

    // 3. Split by newline.
    // Since our Python script already cleaned, deduplicated, and sorted the words,
    // we do not need to call .trim(), .toLowerCase(), or .sort() here.
    return decodedString.split('\n');
  }
}

class WordLoaderException implements Exception {
  final String message;
  const WordLoaderException(this.message);

  @override
  String toString() => 'WordLoaderException: $message';
}