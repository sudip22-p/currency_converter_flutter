import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';
import 'package:currency_converter_v2/screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //intializing provider and loading preferences
  final userChoiceProvider = UserChoiceProvider();
  await userChoiceProvider.initPrefs();
  runApp(
    ChangeNotifierProvider(
      create: (_) => userChoiceProvider,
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
              primary: userChoiceProvider.primaryColor,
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
              primary: userChoiceProvider.primaryColor,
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
