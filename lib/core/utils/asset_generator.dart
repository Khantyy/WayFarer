import 'dart:io';

class AssetGenerator {
  static Future<void> generatePlaceholders() async {
    // Create directories
    final directories = [
      'assets/images',
      'assets/icons',
    ];

    for (var dir in directories) {
      await Directory(dir).create(recursive: true);
    }

    // Placeholder images can be added here if needed

    // Generate placeholder SVG icons
    final icons = {
      'assets/icons/bus.svg': '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="2" y="4" width="20" height="16" rx="2" stroke="black" stroke-width="2"/>
</svg>
''',
      'assets/icons/seat.svg': '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="6" y="6" width="12" height="12" rx="2" stroke="black" stroke-width="2"/>
</svg>
''',
      'assets/icons/ticket.svg': '''
<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="4" y="4" width="16" height="16" rx="2" stroke="black" stroke-width="2"/>
</svg>
''',
    };

    // Create placeholder files
    for (var entry in icons.entries) {
      final file = File(entry.key);
      await file.writeAsString(entry.value);
    }
  }
}