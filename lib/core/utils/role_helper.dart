import 'package:shared_preferences/shared_preferences.dart';
import '../constants/storage_constants.dart';

class RoleHelper {
  static Future<bool> isJobSeeker() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(StorageConstants.userRole) ?? '';
    return role == 'JobSeeker';
  }

  static Future<bool> isRecruiter() async {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString(StorageConstants.userRole) ?? '';
    return role == 'Recruiter';
  }
}
