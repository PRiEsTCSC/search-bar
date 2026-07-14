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
    // Dynamically check if the app is in Dark Mode
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    // Set colors based on the current theme
    final Color defaultTextColor = isDarkMode ? Colors.white70 : Colors.black87;
    final Color unhighlightedColor = isDarkMode
        ? Colors.white38
        : Colors.black38;

    if (query.isEmpty || !fullText.startsWith(query)) {
      return Text(
        fullText,
        style: TextStyle(fontSize: 16, color: defaultTextColor),
      );
    }

    final String matchedPart = fullText.substring(0, query.length);
    final String remainingPart = fullText.substring(query.length);

    return RichText(
      text: TextSpan(
        style: TextStyle(color: defaultTextColor, fontSize: 16.0),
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
            style: TextStyle(color: unhighlightedColor),
          ),
        ],
      ),
    );
  }
}