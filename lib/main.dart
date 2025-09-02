import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';
import 'package:currency_converter_v2/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:currency_converter_v2/provider/my_currencies_provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:currency_converter_v2/hive/currency_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // Register Hive adapters -- serialization between Dart objects and binary data
  Hive.registerAdapter(CurrencyDataAdapter());

  // loading preferences
  final userChoiceProvider = UserChoiceProvider();
  await userChoiceProvider.initPrefs();

  // Initialize my currencies provider first
  final myCurrenciesProvider = MyCurrenciesProvider();
  await myCurrenciesProvider.initialize(
    primaryCurrencyCode: userChoiceProvider.primaryCurrency,
    // connecting the currency provider after initialization
    currencyProvider: null,
  );

  // Initialize currency provider for data with access to saved currencies
  final currencyProvider = CurrencyProvider();
  await currencyProvider.initialize(myCurrenciesProvider: myCurrenciesProvider);

  // Now refresh the currency data with complete provider
  await myCurrenciesProvider.refreshCurrencyData(
    currencyProvider: currencyProvider,
  );

  // Set up callback for primary currency changes
  userChoiceProvider.setOnPrimaryCurrencyChanged((newPrimaryCurrency) async {
    // Ensure currency provider is initialized before updating primary currency
    if (!currencyProvider.isInitialized || currencyProvider.countries.isEmpty) {
      await currencyProvider.initialize();
    }

    await myCurrenciesProvider.updatePrimaryCurrency(
      newPrimaryCurrency,
      currencyProvider: currencyProvider,
    );
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => userChoiceProvider),
        ChangeNotifierProvider(create: (_) => currencyProvider),
        ChangeNotifierProvider(create: (_) => myCurrenciesProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<UserChoiceProvider>(
      builder: (context, userChoiceProvider, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Currency Converter',
          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.light(
              primary: userChoiceProvider
                  .primaryColors[userChoiceProvider.primaryColorKey]!,
              onPrimary: AppColors.blackText,
              surface: AppColors.lightBcgFirst,
              secondaryContainer: AppColors.lightBcgSecond,
              secondary: AppColors.lightInputField,
              tertiary: AppColors.lightModeIconBcg,
              onTertiary: AppColors.lightIconColor,
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.dark(
              primary: userChoiceProvider
                  .primaryColors[userChoiceProvider.primaryColorKey]!,
              onPrimary: AppColors.whiteText,
              surface: AppColors.darkBcgSecond,
              secondaryContainer: AppColors.darkBcgFirst,
              secondary: AppColors.darkInputField,
              tertiary: AppColors.darkModeIconBcg,
              onTertiary: AppColors.darkIconColor,
            ),
          ),
          themeMode: userChoiceProvider.isDark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const HomeScreen(),
        );
      },
    );
  }
}
