import 'package:flutter/material.dart';

import '../services/word_loader.dart';
import '../widgets/highlighted_text.dart';

/// The main search screen with a local trilingual autocomplete field.
///
/// Loads words from a bundled asset and provides real-time autocomplete
/// suggestions with query highlighting.
class AutocompleteScreen extends StatefulWidget {
  const AutocompleteScreen({super.key});

  @override
  State<AutocompleteScreen> createState() => _AutocompleteScreenState();
}

class _AutocompleteScreenState extends State<AutocompleteScreen> {
  final WordLoader _wordLoader = WordLoader();

  List<String> _allWords = [];
  bool _isLoading = true;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _loadLocalWords();
  }

  Future<void> _loadLocalWords() async {
    try {
      final List<String> words = await _wordLoader.loadWords();
      setState(() {
        _allWords = words;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _allWords = [e.toString()];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Trilingual Search'),
        centerTitle: true,
        backgroundColor: Colors.teal.withValues(alpha: 0.1),
      ),
      body: _isLoading
          ? const _LoadingIndicator()
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildAutocomplete(),
                ],
              ),
            ),
    );
  }

  Widget _buildAutocomplete() {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        final String query = textEditingValue.text.trim().toLowerCase();

        // Keep active query updated to sync highlighting accurately
        _currentQuery = query;

        // Require at least 2 letters before searching to prevent UI thrashing
        if (query.isEmpty || query.length < 2) {
          return const Iterable<String>.empty();
        }

        // CRITICAL OPTIMIZATION FOR LOW-END DEVICES:
        // .where() creates a lazy iterable. .take(5) halts the iteration
        // immediately when 5 matches are found, preventing full list scans.
        return _allWords
            .where((String word) => word.startsWith(query))
            .take(5);
      },
      onSelected: (String selection) {
        debugPrint('User selected word: $selection');
        FocusScope.of(context).unfocus(); // Dismiss keyboard
      },
      // Renders custom layout with matching letter highlights
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6.0,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              // Dynamically adapt to screen padding bounds minus app edges
              width: MediaQuery.of(context).size.width - 32,
              constraints: const BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.separated(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: options.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: Colors.black12),
                itemBuilder: (BuildContext context, int index) {
                  final String option = options.elementAt(index);
                  return ListTile(
                    title: HighlightedText(
                      fullText: option,
                      query: _currentQuery,
                    ),
                    onTap: () => onSelected(option),
                  );
                },
              ),
            ),
          ),
        );
      },
      fieldViewBuilder:
          (context, textController, focusNode, onFieldSubmitted) {
        return TextField(
          controller: textController,
          focusNode: focusNode,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            hintText: 'Type English, Igbo, or Pidgin...',
            prefixIcon: const Icon(Icons.search, color: Colors.teal),
            suffixIcon: textController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: Colors.grey),
                    onPressed: () {
                      textController.clear();
                      _currentQuery = '';
                    },
                  )
                : null,
          ),
        );
      },
    );
  }
}

/// A centered loading indicator with a descriptive message.
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.teal),
          SizedBox(height: 16),
          Text('Optimizing dictionary for low-end device RAM...'),
        ],
      ),
    );
  }
}