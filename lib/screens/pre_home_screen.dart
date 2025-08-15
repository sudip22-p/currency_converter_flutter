import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:currency_converter_v2/screens/home_screen.dart';
import 'package:currency_converter_v2/utils/currency_list.dart';

class PreHomeScreen extends StatelessWidget {
  const PreHomeScreen({super.key});
  Future<bool> _checkPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final hasPrimaryCurrency = prefs.containsKey('primary_currency');
    final hasTheme = prefs.containsKey('isDark');
    return hasPrimaryCurrency && hasTheme;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _checkPreferences(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else {
          final hasPreferences = snapshot.data ?? false;
          return hasPreferences ? HomeScreen() : UserChoiceScreen();
        }
      },
    );
  }
}

class UserChoiceScreen extends StatefulWidget {
  const UserChoiceScreen({super.key});

  @override
  State<UserChoiceScreen> createState() => _UserChoiceScreenState();
}

class _UserChoiceScreenState extends State<UserChoiceScreen> {
  final currencyDropDownKey = GlobalKey<DropdownSearchState<String>>();
  final themeDropDownKey = GlobalKey<DropdownSearchState<String>>();
  final List<String> themeNames = ['Light', 'Dark'];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose your preferences'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        centerTitle: true,
        elevation: 4,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)], // soft pastel
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            Text(
              'Please select your primary currency\nand theme as per your preference.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
                color: Colors.blueGrey.shade700,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),

            Flexible(
              child: CurrencyDropDown(currencyDropDownKey: currencyDropDownKey),
            ),
            const SizedBox(height: 20),
            //make dropdown search for theme selection using basic dropdown menu not search needed here
            Flexible(
              child: ThemeDropDown(
                themeDropDownKey: themeDropDownKey,
                themeNames: themeNames,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Colors.blueAccent,
              ),
              onPressed: () {
                final selectedCurrency =
                    currencyDropDownKey.currentState?.getSelectedItem;
                final selectedTheme =
                    themeDropDownKey.currentState?.getSelectedItem;

                // check if both selections are made and store them using shared preferences
                if (selectedCurrency != null && selectedTheme != null) {
                  SharedPreferences.getInstance().then((prefs) {
                    prefs.setString('primary_currency', selectedCurrency);
                    if (selectedTheme == 'Dark') {
                      prefs.setBool('isDark', true);
                    } else {
                      prefs.setBool('isDark', false);
                    }
                    if (context.mounted) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => HomeScreen()),
                      );
                    }
                  });
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please select both options')),
                  );
                }
              },
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CurrencyDropDown extends StatelessWidget {
  const CurrencyDropDown({super.key, required this.currencyDropDownKey});

  final GlobalKey<DropdownSearchState<String>> currencyDropDownKey;

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<String>(
      key: currencyDropDownKey,
      selectedItem: currencyNames.first,
      items: (String? filter, _) {
        final results = currencyNames
            .where(
              (item) =>
                  item.toLowerCase().contains(filter?.toLowerCase() ?? ''),
            )
            .toList();
        return results;
      },
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText: 'primary currency',
          prefixIcon: const Icon(Icons.attach_money),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      popupProps: PopupProps.menu(
        fit: FlexFit.loose,
        constraints: BoxConstraints(),
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            labelText: 'Search currency',
            border: OutlineInputBorder(),
          ),
        ),
      ),
    );
  }
}

class ThemeDropDown extends StatelessWidget {
  const ThemeDropDown({
    super.key,
    required this.themeDropDownKey,
    required this.themeNames,
  });

  final GlobalKey<DropdownSearchState<String>> themeDropDownKey;
  final List<String> themeNames;

  @override
  Widget build(BuildContext context) {
    return DropdownSearch<String>(
      key: themeDropDownKey,
      items: (String? filter, _) {
        return themeNames;
      },
      selectedItem: themeNames.first,
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          labelText: 'preferred theme',
          prefixIcon: const Icon(Icons.color_lens),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      popupProps: PopupProps.menu(
        fit: FlexFit.loose,
        constraints: BoxConstraints(),
      ),
    );
  }
}
