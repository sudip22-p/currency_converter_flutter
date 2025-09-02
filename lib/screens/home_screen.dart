import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:currency_converter_v2/widgets/single_mode_converter.dart';
import 'package:currency_converter_v2/widgets/multi_mode_converter.dart';
import 'package:currency_converter_v2/screens/my_currencies.dart';
import 'package:currency_converter_v2/screens/settings_screen.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';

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
            Flexible(
              child: Text(
                _selectedIndex == 0
                    ? 'Currency converter'
                    : _selectedIndex == 1
                    ? 'My Currencies'
                    : 'Settings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                  color: Theme.of(context).colorScheme.onPrimary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        actions: [
          _selectedIndex == 0
              ? HomePageActions(userChoiceProvider: userChoiceProvider)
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

class HomePageActions extends StatelessWidget {
  const HomePageActions({super.key, required this.userChoiceProvider});

  final UserChoiceProvider userChoiceProvider;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // WiFi status indicator
        Consumer<CurrencyProvider>(
          builder: (context, currencyProvider, _) {
            final isOffline = currencyProvider.isInOfflineMode();
            
            return Tooltip(
              message: isOffline ? "Offline Mode" : "Online Mode",
              child: GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Row(
                        children: [
                          Icon(
                            isOffline ? Icons.wifi_off : Icons.wifi,
                            color: isOffline ? Colors.red : Colors.green,
                          ),
                          SizedBox(width: 10),
                          Text(isOffline ? 'Offline Mode' : 'Online Mode'),
                        ],
                      ),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isOffline
                              ? 'App is currently in offline mode. You can only convert between currencies you\'ve saved in "My Currencies" using previously stored rates.'
                              : 'App is currently in online mode. You can convert between any available currencies using real-time rates.',
                          ),
                          SizedBox(height: 16),
                          if (isOffline && currencyProvider.error != null)
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Error details: ${currencyProvider.error}',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          SizedBox(height: 16),
                          Text(
                            isOffline
                              ? 'Tap the refresh button to try reconnecting when internet is available.'
                              : 'All features are available in online mode.',
                            style: TextStyle(fontStyle: FontStyle.italic),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text('Close'),
                        ),
                        if (isOffline)
                          ElevatedButton.icon(
                            icon: Icon(Icons.refresh, size: 16),
                            label: Text('Try Reconnecting'),
                            onPressed: () {
                              Navigator.of(context).pop();
                              // Try to reconnect
                              currencyProvider.fetchCountries();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Attempting to reconnect...'),
                                  duration: Duration(seconds: 2),
                                )
                              );
                            },
                          ),
                      ],
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(8.0),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.wifi,
                        size: 20.0,
                        color: isOffline 
                          ? Theme.of(context).colorScheme.error.withOpacity(0.7)
                          : Colors.green,
                      ),
                      if (isOffline)
                        Transform.rotate(
                          angle: -0.785398, // 45 degrees in radians
                          child: Container(
                            width: 24.0,
                            height: 2.0,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.error,
                              borderRadius: BorderRadius.circular(1.0),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        
        // Reload button
        Consumer<CurrencyProvider>(
          builder: (context, currencyProvider, _) {
            return GestureDetector(
              onTap: () async {
                // Show loading indicator
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text('Reloading currency data...'),
                      ],
                    ),
                    duration: Duration(seconds: 2),
                  ),
                );

                // Fetch fresh data
                await currencyProvider.fetchCountries();

                if (context.mounted) {
                  // Reload my currencies if necessary
                  final myCurrenciesProvider =
                      Provider.of<MyCurrenciesProvider>(context, listen: false);
                  if (myCurrenciesProvider.myCurrencies.isNotEmpty) {
                    await myCurrenciesProvider.updateAllRates();
                  }
                }

                // Show success message
                if (currencyProvider.error == null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Currency data refreshed successfully!'),
                      backgroundColor: Colors.green,
                      duration: Duration(seconds: 2),
                    ),
                  );
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed to refresh data: ${currencyProvider.error ?? "Unknown error"}',
                        ),
                        backgroundColor: Colors.red,
                        duration: Duration(seconds: 3),
                      ),
                    );
                  }
                }
              },
              child: Icon(
                Icons.refresh,
                size: 21.0,
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          },
        ),
        SizedBox(width: 12.0),
        // Theme toggle button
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
      radius: const Radius.circular(8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight, // at least fill screen height
              ),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min, // shrink to fit when small
                  children: [
                    isMultiMode ? MultiModeConverter() : SingleModeConverter(),
                    const SizedBox(height: 25.0),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
