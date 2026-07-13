import 'package:flutter/material.dart';

/// Displays a [fullText] string with the [query] portion highlighted in bold
/// teal if it appears at the beginning of the text.
class HighlightedText extends StatelessWidget {
  final String fullText;
  final String query;

  const HighlightedText({
    super.key,
    required this.fullText,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty || !fullText.startsWith(query)) {
      return Text(
        fullText,
        style: const TextStyle(fontSize: 16, color: Colors.black87),
      );
    }

    final String matchedPart = fullText.substring(0, query.length);
    final String remainingPart = fullText.substring(query.length);

    return RichText(
      text: TextSpan(
        style: const TextStyle(color: Colors.black87, fontSize: 16.0),
        children: [
          TextSpan(
            text: matchedPart,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          TextSpan(
            text: remainingPart,
            style: const TextStyle(color: Colors.black38),
          ),
        ],
      ),
    );
  }
}