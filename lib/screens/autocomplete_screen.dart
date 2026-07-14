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
  bool _showMore = false;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Trilingual Search'),
        centerTitle: true,
      ),
      body: RefreshIndicator(
        onRefresh: _loadDictionary,
        child: _isLoading
            ? const _LoadingIndicator()
            : _errorMessage != null
            ? _buildErrorState()
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                      children: [_buildAutocomplete()]),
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

        final limit = _showMore ? 15 : 5;
        return _service.getSuggestions(query, limit: limit);
      },
      onSelected: (selection) {
        debugPrint('Selected: $selection');
        FocusScope.of(context).unfocus();
      },
      optionsViewBuilder: (context, onSelected, options) {
        final query = _currentQuery;
        final hasMore = options.length >= (_showMore ? 15 : 5);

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
                        '${options.length} suggestion${options.length > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  Expanded(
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
                            onTap: () => onSelected(option),
                          ),
                        );
                      },
                    ),
                  ),
                  if (hasMore && !_showMore)
                    TextButton(
                      onPressed: () => setState(() => _showMore = true),
                      child: const Text('Show more results'),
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
                      setState(() => _showMore = false);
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