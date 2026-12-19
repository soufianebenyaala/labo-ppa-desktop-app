import 'package:labo_ppa/core/utils/app_logger.dart';
import 'package:logger/logger.dart';

/// Logger that prints nothing (tests that expect errors stay readable).
final Logger silentLogger = createAppLogger(level: Level.off);
