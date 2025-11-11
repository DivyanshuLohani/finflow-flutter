import 'package:shared_preferences/shared_preferences.dart';

class TutorialService {
  // --- Home Page ---
  static const String _homePageTutorialKey = 'seenHomePageTutorial';

  Future<bool> shouldShowHomeTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_homePageTutorialKey) ?? false);
  }

  Future<void> markHomeTutorialAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_homePageTutorialKey, true);
  }

  // --- Categories Page ---
  // You can add flags for other pages here
  static const String _categoryPageTutorialKey = 'seenCategoryPageTutorial';

  Future<bool> shouldShowCategoryTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    return !(prefs.getBool(_categoryPageTutorialKey) ?? false);
  }

  Future<void> markCategoryTutorialAsSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_categoryPageTutorialKey, true);
  }
}