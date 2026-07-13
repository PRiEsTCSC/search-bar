import 'package:flutter/material.dart';

import 'screens/autocomplete_screen.dart';

/// The root widget for the Local Autocomplete application.
///
/// Configures the Material theme and sets [AutocompleteScreen] as the home.
class LocalAutocompleteApp extends StatelessWidget {
  const LocalAutocompleteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const AutocompleteScreen(),
    );
  }
}