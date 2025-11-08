import 'dart:io';

class MyPlatform {
  static const tvMode = String.fromEnvironment('TV_MODE', defaultValue: 'OFF');
  static const devMode = String.fromEnvironment('DEV_MODE', defaultValue: 'OFF');

  static bool get isTv => tvMode == 'ON';
  // static bool get isTv => false;

  static bool get isDev => devMode == 'ON';

  static bool get isIOS => !isTv && Platform.isIOS;

  static bool get isAndroid => !isTv && Platform.isAndroid;

  static bool get isTVOS => isTv && Platform.isIOS;

  static bool get isAndroidTV => isTv && Platform.isAndroid;
}
