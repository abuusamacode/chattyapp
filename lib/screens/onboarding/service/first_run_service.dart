import 'package:shared_preferences/shared_preferences.dart';

class FirstRunService {
  static const String _firstRunKey = 'isFirstRun';

  Future<bool> isFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    final isFirst = prefs.getBool(_firstRunKey) ?? true;
    if (isFirst) {
      await prefs.setBool(_firstRunKey, false);
    }
    return isFirst;
  }
}
