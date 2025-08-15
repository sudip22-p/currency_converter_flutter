import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:currency_converter_v2/widgets/single_mode_converter.dart';
import 'package:currency_converter_v2/widgets/multi_mode_converter.dart';
import 'package:currency_converter_v2/screens/my_currencies.dart';
import 'package:currency_converter_v2/screens/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool isMultiMode = false;
  bool isDark = false;
  Color primaryColor = AppColors.primaryColors[0];
  bool _loading_preferences = true;

  Future<void> _loadAppPreference() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDark = prefs.getBool('isDark') ?? false;
      isMultiMode = prefs.getBool('isMultiMode') ?? false;
      final primaryColorIndex = prefs.getInt('primaryColorIndex') ?? 0;
      primaryColor = AppColors.primaryColors[primaryColorIndex];
      _selectedIndex = 0;
      _loading_preferences = false;
    });
  }

  Future<void> _saveThemePreference(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      isDark = !isDark;
    });
    await prefs.setBool('isDark', isDark);
  }

  @override
  void initState() {
    super.initState();
    _loadAppPreference();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading_preferences) {
      return Scaffold(
        backgroundColor: Colors.grey[900],
        body: Center(
          child: CircularProgressIndicator(
            color: const Color.fromARGB(255, 69, 67, 65),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            SizedBox(width: 10.0),
            Icon(Icons.swap_horiz, size: 32.0, color: primaryColor),
            SizedBox(width: 3.0),
            Text(
              'Currency converter',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
                color: isDark ? AppColors.whiteText : AppColors.blackText,
                height: 1.4,
              ),
            ),
          ],
        ),
        backgroundColor: isDark
            ? AppColors.darkBcgSecond
            : AppColors.lightBcgFirst,
        actions: [
          GestureDetector(
            onTap: () {
              _saveThemePreference(isDark);
            },
            child: Container(
              margin: EdgeInsets.all(8.0),
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(50.0)),
                color: isDark
                    ? AppColors.darkModeIconBcg
                    : AppColors.lightModeIconBcg,
              ),
              child: Icon(
                !isDark ? Icons.dark_mode_outlined : Icons.wb_sunny_outlined,
                size: 15.0,
                color: !isDark
                    ? Color.fromARGB(255, 167, 185, 209)
                    : Color(0xFFF4A011),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark
                ? const Color.fromARGB(255, 75, 78, 78)
                : const Color.fromARGB(255, 184, 191, 202),
            width: 0.5,
          ),
          color: isDark ? AppColors.darkBcgFirst : AppColors.lightBcgSecond,
        ),
        child: _selectedIndex == 0
            ? CurrencyConverter(
                isDark: isDark,
                isMultiMode: isMultiMode,
                primaryColor: primaryColor,
              )
            : _selectedIndex == 1
            ? MyCurrenciesScreen(isDark: isDark, primaryColor: primaryColor)
            : SettingsScreen(
                isDark: isDark,
                isMultiMode: isMultiMode,
                primaryColor: primaryColor,
              ),
      ),
      bottomNavigationBar: Container(
        color: isDark ? AppColors.darkBcgSecond : AppColors.lightBcgFirst,
        padding: const EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 10.0,
          bottom: 15.0,
        ),
        child: GNav(
          gap: 6,
          activeColor: primaryColor,
          iconSize: 24,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          duration: Duration(milliseconds: 300),
          color: isDark ? AppColors.whiteText : AppColors.blackText,
          tabs: [
            GButton(icon: Icons.home_outlined, text: 'Home'),
            GButton(icon: Icons.attach_money_outlined, text: 'My Currencies'),
            GButton(icon: Icons.settings_outlined, text: 'Settings'),
          ],
          selectedIndex: _selectedIndex,
          onTabChange: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
      ),
    );
  }
}

class CurrencyConverter extends StatelessWidget {
  const CurrencyConverter({
    super.key,
    required this.isDark,
    required this.isMultiMode,
    required this.primaryColor,
  });

  final bool isDark;
  final bool isMultiMode;
  final Color primaryColor;

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      thumbVisibility: true,
      thickness: 5,
      radius: Radius.circular(8),
      child: SingleChildScrollView(
        child: Column(
          children: [
            isMultiMode
                ? MultiModeConverter(isDark: isDark, primaryColor: primaryColor)
                : SingleModeConverter(
                    isDark: isDark,
                    primaryColor: primaryColor,
                  ),
            SizedBox(height: 25.0),
          ],
        ),
      ),
    );
  }
}
