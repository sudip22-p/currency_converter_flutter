import 'package:flutter/material.dart';
import 'package:currency_converter_v2/utils/colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.isDark,
    required this.isMultiMode,
    required this.primaryColor,
  });
  final bool isDark;
  final bool isMultiMode;
  final Color primaryColor;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final bool isDark = widget.isDark;
    final bool isMultiMode = widget.isMultiMode;
    final Color primaryColor = widget.primaryColor;

    return Center(
      child: Text(
        'Settings',
        style: TextStyle(
          fontSize: 24,
          color: isDark ? AppColors.whiteText : AppColors.blackText,
        ),
      ),
    );
  }
}
