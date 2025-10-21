import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:window_size/window_size.dart';

class PlatformConfig {
  static void configure() {
    if (kIsWeb) {
      _configureWeb();
    } else if (defaultTargetPlatform == TargetPlatform.windows) {
      _configureWindows();
    }
  }

  static void _configureWeb() {
    // Web-specific configurations
  }

  static void _configureWindows() {
    // Set minimum window size
    setWindowMinSize(const Size(800, 600));
    
    // Set initial window size
    setWindowFrame(
      Rect.fromCenter(
        center: Offset.zero,
        width: 1024,
        height: 768,
      ),
    );

    // Set window title
    setWindowTitle('WayFarer');
  }
}