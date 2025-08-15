import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Settings',
        style: TextStyle(
          fontSize: 24,
          color: 1 == 1 ? AppColors.whiteText : AppColors.blackText,
        ),
      ),
    );
  }
}
