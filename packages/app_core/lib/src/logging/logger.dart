abstract interface class Logger {
  void debug(String message);
  void info(String message);
  void warning(String message);
  void error(String message, {Object? error, StackTrace? stackTrace});
}

final class ConsoleLogger implements Logger {
  const ConsoleLogger();

  @override
  void debug(String message) => _log('DEBUG', message);

  @override
  void info(String message) => _log('INFO', message);

  @override
  void warning(String message) => _log('WARN', message);

  @override
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    _log('ERROR', message);
    if (error != null) _log('ERROR', error.toString());
  }

  void _log(String level, String message) {
    // ignore: avoid_print
    print('[$level] $message');
  }
}
