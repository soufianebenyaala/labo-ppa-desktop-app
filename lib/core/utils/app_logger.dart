import 'dart:io';

import 'package:logger/logger.dart';
import 'package:path/path.dart' as p;

/// Builds the application logger.
///
/// Logs go to the console and, when [logDirectory] is given, to rotating
/// local files (1 MB each, 10 files kept). Nothing is sent over the network.
Logger createAppLogger({Directory? logDirectory, Level level = Level.info}) {
  final outputs = <LogOutput>[ConsoleOutput()];
  if (logDirectory != null) {
    outputs.add(
      AdvancedFileOutput(
        path: logDirectory.path,
        latestFileName: 'labo_ppa.log',
        maxRotatedFilesCount: 10,
      ),
    );
  }
  return Logger(
    level: level,
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 12,
      colors: false,
      printEmojis: false,
      dateTimeFormat: DateTimeFormat.dateAndTime,
    ),
    output: MultiOutput(outputs),
  );
}

/// Path of the current log file inside [logDirectory].
String currentLogFilePath(Directory logDirectory) =>
    p.join(logDirectory.path, 'labo_ppa.log');
