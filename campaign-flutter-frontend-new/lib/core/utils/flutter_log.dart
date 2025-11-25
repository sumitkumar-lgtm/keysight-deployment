import 'dart:developer' as dev;

class FlutterDev {
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';

  static void log(final dynamic message) {
    dev.log('$_yellow[INFO] $message$_reset');
  }

  static void errorLog(final dynamic message) {
    dev.log('$_red[ERROR] $message$_reset');
  }

  static void successLog(final dynamic message) {
    dev.log('$_green[SUCCESS] $message$_reset');
  }
}
