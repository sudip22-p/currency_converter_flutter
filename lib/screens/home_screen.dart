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
              _selectedIndex == 0
                  ? Icons.swap_horiz
                  : _selectedIndex == 1
                  ? Icons.favorite_border
                  : Icons.settings,
              size: 24.0,
              color: Theme.of(context).colorScheme.primary,
            ),
            SizedBox(width: 10.0),
            Text(
              _selectedIndex == 0
                  ? 'Currency converter'
                  : _selectedIndex == 1
                  ? 'My Currencies'
                  : 'Settings',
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
          _selectedIndex == 0
              ? HomePageAction(userChoiceProvider: userChoiceProvider)
              : const SizedBox.shrink(),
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
          color: Theme.of(context).colorScheme.secondaryContainer,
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
          activeColor: Theme.of(context).colorScheme.primary,

          iconSize: 24,
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          duration: Duration(milliseconds: 300),
          color: Theme.of(context).colorScheme.onPrimary,
          tabs: [
            GButton(icon: Icons.home_outlined, text: 'Home'),
            GButton(
              icon: Icons.favorite_outline_outlined,
              text: 'My Currencies',
            ),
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

class HomePageAction extends StatelessWidget {
  const HomePageAction({super.key, required this.userChoiceProvider});

  final UserChoiceProvider userChoiceProvider;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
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
            // SingleModeConverter(),
            // MultiModeConverter(),
            SizedBox(height: 25.0),
          ],
        ),
      ),
    );
  }
}
