import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:currency_converter_v2/widgets/single_mode_converter.dart';
import 'package:currency_converter_v2/widgets/multi_mode_converter.dart';
import 'package:currency_converter_v2/screens/my_currencies.dart';
import 'package:currency_converter_v2/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  @override
  Widget build(BuildContext context) {
    final userChoiceProvider = context.watch<UserChoiceProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            SizedBox(width: 10.0),
            Icon(
              Icons.swap_horiz,
              size: 32.0,
              color: userChoiceProvider.primaryColor,
            ),
            SizedBox(width: 3.0),
            Text(
              'Currency converter',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
                color: Theme.of(context).colorScheme.onPrimary,
                height: 1.4,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          GestureDetector(
            onTap: () {
              userChoiceProvider.setDarkMode(!userChoiceProvider.isDark);
            },
            child: Container(
              margin: EdgeInsets.all(8.0),
              padding: EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(50.0)),
                color: Theme.of(context).colorScheme.tertiary,
              ),
              child: Icon(
                !userChoiceProvider.isDark
                    ? Icons.dark_mode_outlined
                    : Icons.wb_sunny_outlined,
                size: 15.0,
                color: Theme.of(context).colorScheme.onTertiary,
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
            color: userChoiceProvider.isDark
                ? const Color.fromARGB(255, 75, 78, 78)
                : const Color.fromARGB(255, 184, 191, 202),
            width: 0.5,
          ),
          color: Theme.of(context).colorScheme.surface,
        ),
        child: _selectedIndex == 0
            ? CurrencyConverter(isMultiMode: userChoiceProvider.isMultiMode)
            : _selectedIndex == 1
            ? MyCurrenciesScreen()
            : SettingsScreen(),
      ),
      bottomNavigationBar: Container(
        color: Theme.of(context).colorScheme.surface,
        padding: const EdgeInsets.only(
          left: 20.0,
          right: 20.0,
          top: 10.0,
          bottom: 15.0,
        ),
        child: GNav(
          gap: 6,
          activeColor: userChoiceProvider.primaryColor,
          iconSize: 24,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          duration: Duration(milliseconds: 300),
          color: Theme.of(context).colorScheme.onPrimary,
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
  const CurrencyConverter({super.key, required this.isMultiMode});
  final bool isMultiMode;
  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      thumbVisibility: true,
      thickness: 5,
      radius: Radius.circular(8),
      child: SingleChildScrollView(
        child: Column(
          children: [
            isMultiMode ? MultiModeConverter() : SingleModeConverter(),
            SizedBox(height: 25.0),
          ],
        ),
      ),
    );
  }
}
