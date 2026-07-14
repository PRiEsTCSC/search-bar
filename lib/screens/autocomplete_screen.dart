import 'package:flutter/material.dart';
import 'dart:async';

import '../services/autocomplete_service.dart';
import '../widgets/highlighted_text.dart';

class AutocompleteScreen extends StatefulWidget {
  const AutocompleteScreen({super.key});
  @override
  State<AutocompleteScreen> createState() => _AutocompleteScreenState();
}

class _AutocompleteScreenState extends State<AutocompleteScreen> {
  final AutocompleteService _service = AutocompleteService();
  Timer? _debounceTimer;
  String _currentQuery = '';
  bool _isLoading = true;
  String? _errorMessage;

  // --- New User Settings ---
  bool _matchAnywhere = false;
  double _maxResults = 10; // Default limit

  @override
  void initState() {
    super.initState();
    _loadDictionary();
  }

  Future<void> _loadDictionary() async {
    setState(() => _isLoading = true);
    try {
      await _service.loadDictionary();
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  /// Triggers the animated pop-up modal when a word is tapped
  void _showWordModal(String word) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Dismiss",
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: ScaleTransition(
            // Creates the "pop" effect
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: FadeTransition(
              opacity: animation,
              child: AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.teal,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      word,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text("Close"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Trilingual Search'),
        centerTitle: true,
      ),
      // --- Sidebar Drawer Added Here ---
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Search Settings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Match Anywhere'),
                subtitle: const Text('Find query anywhere in the word'),
                value: _matchAnywhere,
                activeColor: Colors.teal,
                onChanged: (val) {
                  setState(() => _matchAnywhere = val);
                  Navigator.pop(context); // Close drawer on change
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Text(
                  'Max Results: ${_maxResults.toInt()}',
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              Slider(
                value: _maxResults,
                min: 1,
                max: 100,
                divisions: 99,
                label: _maxResults.toInt().toString(),
                activeColor: Colors.teal,
                onChanged: (val) => setState(() => _maxResults = val),
              ),
            ],
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDictionary,
        child: _isLoading
            ? const _LoadingIndicator()
            : _errorMessage != null
            ? _buildErrorState()
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(children: [_buildAutocomplete()]),
              ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text('Failed to load dictionary:\n$_errorMessage'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadDictionary,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildAutocomplete() {
    return Autocomplete<String>(
      optionsBuilder: (TextEditingValue textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        _currentQuery = query;
        if (query.length < 2) return const Iterable.empty();

        // Use user-defined settings
        return _service.getSuggestions(
          query,
          limit: _maxResults.toInt(),
          matchAnywhere: _matchAnywhere,
        );
      },
      onSelected: (selection) {
        FocusScope.of(context).unfocus();
        _showWordModal(selection); // Trigger modal
      },
      optionsViewBuilder: (context, onSelected, options) {
        final query = _currentQuery;

        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: MediaQuery.of(context).size.width - 32,
              constraints: const BoxConstraints(maxHeight: 320),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (options.isEmpty && query.length >= 2)
                    const ListTile(
                      title: Text(
                        'No matches found',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                  if (options.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        'Showing ${options.length} results',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  Expanded(
                    // Added Scrollbar to fix the display bug visually
                    child: Scrollbar(
                      thumbVisibility: true,
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: options.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final option = options.elementAt(index);
                          return RepaintBoundary(
                            child: ListTile(
                              title: HighlightedText(
                                fullText: option,
                                query: query,
                              ),
                              onTap: () => onSelected(
                                option,
                              ), // This routes to onSelected above
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      fieldViewBuilder: (context, textController, focusNode, onFieldSubmitted) {
        return TextField(
          controller: textController,
          focusNode: focusNode,
          onChanged: (_) {
            _debounceTimer?.cancel();
            _debounceTimer = Timer(const Duration(milliseconds: 200), () {});
          },
          decoration: InputDecoration(
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
            hintText: 'Type English, Igbo, or Pidgin...',
            prefixIcon: const Icon(Icons.search, color: Colors.teal),
            suffixIcon: textController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      textController.clear();
                      _currentQuery = '';
                      setState(() {});
                    },
                  )
                : null,
          ),
        );
      },
    );
  }
}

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