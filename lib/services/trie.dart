class TrieNode {
  final Map<String, TrieNode> children = {};
  bool isEndOfWord = false;
  final List<String> words = [];
}

class Trie {
  final TrieNode root = TrieNode();

  void insert(String word) {
    if (word.isEmpty) return;
    TrieNode node = root;
    for (int i = 0; i < word.length; i++) {
      final char = word[i];
      node.children.putIfAbsent(char, () => TrieNode());
      node = node.children[char]!;
    }
    node.isEndOfWord = true;
    if (!node.words.contains(word)) {
      node.words.add(word);
    }
  }

  List<String> searchPrefix(String prefix, {int limit = 5}) {
    if (prefix.isEmpty) return [];
    final TrieNode? node = _findNode(prefix);
    if (node == null) return [];

    final results = <String>[];
    _collectWords(node, results, limit);
    return results;
  }

  TrieNode? _findNode(String prefix) {
    TrieNode node = root;
    for (int i = 0; i < prefix.length; i++) {
      final char = prefix[i];
      if (!node.children.containsKey(char)) return null;
      node = node.children[char]!;
    }
    return node;
  }

  void _collectWords(TrieNode node, List<String> results, int limit) {
    if (results.length >= limit) return;

    // Add words at current node
    if (node.isEndOfWord) {
      for (var word in node.words) {
        if (!results.contains(word)) {
          results.add(word);
          if (results.length >= limit) return;
        }
      }
    }

    // Recurse on children in sorted order
    final sortedKeys = node.children.keys.toList()..sort();
    for (var char in sortedKeys) {
      _collectWords(node.children[char]!, results, limit);
      if (results.length >= limit) return;
    }
  }

  static Trie buildFromList(List<String> words) {
    final trie = Trie();
    for (final word in words) {
      trie.insert(word);
    }
    return trie;
  }
}