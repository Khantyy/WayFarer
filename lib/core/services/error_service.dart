import 'package:flutter/foundation.dart';
import 'package:logging/logging.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class ErrorService {
  static final ErrorService _instance = ErrorService._internal();
  late Logger _logger;
  bool _initialized = false;

  factory ErrorService() {
    return _instance;
  }

  ErrorService._internal();

  Future<void> initialize() async {
    if (_initialized) return;

    _logger = Logger('WayFarer');
    Logger.root.level = Level.ALL;

    Logger.root.onRecord.listen((record) async {
      if (kDebugMode) {
        print('${record.level.name}: ${record.time}: ${record.message}');
        if (record.error != null) {
          print('Error: ${record.error}');
        }
        if (record.stackTrace != null) {
          print('Stack trace: ${record.stackTrace}');
        }
      }

      await _logToFile(record);
    });

    _initialized = true;
  }

  Future<void> _logToFile(LogRecord record) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/wayfarer.log');
      
      final log = '${record.time}: ${record.level.name}: ${record.message}\n'
          '${record.error ?? ''}\n'
          '${record.stackTrace ?? ''}\n';
      
      await file.writeAsString(log, mode: FileMode.append);
    } catch (e) {
      if (kDebugMode) {
        print('Failed to write to log file: $e');
      }
    }
  }

  void logInfo(String message) {
    _logger.info(message);
  }

  void logWarning(String message) {
    _logger.warning(message);
  }

  void logError(String message, [Error? error, StackTrace? stackTrace]) {
    _logger.severe(message, error, stackTrace);
  }

  Future<String> getLogContents() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/wayfarer.log');
      
      if (!await file.exists()) {
        return 'No logs available';
      }
      
      return await file.readAsString();
    } catch (e) {
      return 'Failed to read logs: $e';
    }
  }

  Future<void> clearLogs() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/wayfarer.log');
      
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      _logger.severe('Failed to clear logs: $e');
    }
  }
}