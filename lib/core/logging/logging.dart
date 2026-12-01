/// Local file log (`logs/app_<date>.log`, 7-day rotation) and global error
/// capture (DESIGN §1.2, DECISIONS P5).
library;

export 'app_logger.dart';
export 'error_capture.dart';
export 'file_logger.dart';
export 'logging_providers.dart';
export 'simple_loggers.dart';
