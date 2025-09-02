import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/provider/currency_provider.dart';
import 'package:heroicons/heroicons.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:currency_converter_v2/widgets/currency_drop_down.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late String selectedPrimaryCurrency = '';
  @override
  void initState() {
    super.initState();
    final userChoiceProvider = context.read<UserChoiceProvider>();
    selectedPrimaryCurrency = userChoiceProvider.primaryCurrency;
  }

  @override
  Widget build(BuildContext context) {
    final userChoiceProvider = context.watch<UserChoiceProvider>();

    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: 10.0),
          ItemContainer(
            child: Appearance(userChoiceProvider: userChoiceProvider),
          ),
          SizedBox(height: 8.0),
          ItemContainer(
            child: ColorTheme(userChoiceProvider: userChoiceProvider),
          ),
          SizedBox(height: 8.0),
          ItemContainer(child: currencyOptions(context, userChoiceProvider)),
          SizedBox(height: 8.0),
          ItemContainer(child: About()),
          SizedBox(height: 8.0),
          ItemContainer(child: HelpCenter()),
          SizedBox(height: 8.0),
          ItemContainer(child: SupportFeedback()),
          SizedBox(height: 20.0),
          Text(
            "Made with ❤️ for currency conversion",
            style: TextStyle(
              fontSize: 14.0,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          Text(
            "© 2025 Currency Converter. All rights reserved.",
            style: TextStyle(
              fontSize: 14.0,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: 20.0),
        ],
      ),
    );
  }

  Column currencyOptions(
    BuildContext context,
    UserChoiceProvider userChoiceProvider,
  ) {
    final currencyProvider = context.watch<CurrencyProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HeroIcon(
              HeroIcons.globeAlt,
              style: HeroIconStyle.outline,
              color: Color(0xFF3B82F6),
              size: 18,
            ),
            SizedBox(width: 8.0),
            Flexible(
              child: Text(
                "Currency Options",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 5.0),
        DropDownCurrency(
          countries: currencyProvider.countries,
          selectedCurrencyCode: selectedPrimaryCurrency,
          label: "Primary Currency",
          onChanged: (newValue) {
            setState(() {
              selectedPrimaryCurrency = newValue;
              userChoiceProvider.setPrimaryCurrency(newValue);
            });
          },
        ),
        Text(
          "Your default base currency for conversions",
          style: TextStyle(
            fontSize: 14.0,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        Divider(
          color: Theme.of(context).colorScheme.onPrimary,
          thickness: 0.5,
          height: 10,
        ),
        SizedBox(height: 20.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Converter Mode",
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                SizedBox(height: 5.0),
                Text(
                  "Multi-currency comparison",
                  style: TextStyle(
                    fontSize: 14.0,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            FlutterSwitch(
              width: 55,
              height: 30,
              toggleSize: 25.0,
              value: userChoiceProvider.isMultiMode,
              onToggle: (val) => userChoiceProvider.setMultiMode(val),
              activeColor: Theme.of(context).colorScheme.primary,
              inactiveColor: const Color.fromARGB(
                255,
                163,
                160,
                160,
              ).withAlpha(77),
              toggleColor: Theme.of(context).colorScheme.surface,
            ),
          ],
        ),
        SizedBox(height: 5.0),
      ],
    );
  }
}

class SupportFeedback extends StatelessWidget {
  const SupportFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            HeroIcon(
              HeroIcons.chatBubbleOvalLeft,
              style: HeroIconStyle.outline,
              color: const Color(0xFF22C55E),
              size: 18,
            ),
            SizedBox(width: 8.0),
            Flexible(
              child: Text(
                "Support & Feedback",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.0),
        IconTextRow(
          icon: Icons.forward_to_inbox_rounded,
          text: "Contact Support",
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        SizedBox(height: 5.0),
        IconTextRow(
          icon: Icons.favorite_outline_outlined,
          text: "Rate This App",
          color: const Color(0xFFEF4444),
        ),
        SizedBox(height: 5.0),
        IconTextRow(
          icon: Icons.feedback_outlined,
          text: "Send Feedback",
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ],
    );
  }
}

class HelpCenter extends StatelessWidget {
  const HelpCenter({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.help_outline, color: Colors.blue, size: 18.0),
            SizedBox(width: 8.0),
            Flexible(
              child: Text(
                "Help Center",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.0),
        IconTextRow(
          icon: Icons.description_outlined,
          text: "How to use",
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        SizedBox(height: 5.0),
        IconTextRow(
          icon: Icons.info_outline,
          text: "FAQ",
          color: Theme.of(context).colorScheme.onPrimary,
        ),
        SizedBox(height: 5.0),
        IconTextRow(
          icon: Icons.shield_outlined,
          text: "Privacy Policy",
          color: Theme.of(context).colorScheme.onPrimary,
        ),
      ],
    );
  }
}

class IconTextRow extends StatelessWidget {
  const IconTextRow({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final snackBar = SnackBar(
          content: Text(
            'Help, Support & Feedback will be available soon.',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          duration: Duration(seconds: 1),
        );

        ScaffoldMessenger.of(context).showSnackBar(snackBar);
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(
            color: Theme.of(context).colorScheme.onPrimary.withAlpha(26),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18.0),
            SizedBox(width: 8.0),
            Flexible(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class About extends StatelessWidget {
  const About({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.info_outline, color: Colors.purple, size: 18.0),
            SizedBox(width: 8.0),
            Flexible(
              child: Text(
                "About",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimary,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10.0),
        Text(
          "Currency Converter",
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(height: 5.0),
        Text(
          "Version 1.0.0",
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w400,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(height: 5.0),

        Divider(color: Theme.of(context).colorScheme.onPrimary, thickness: 0.5),
        SizedBox(height: 5.0),
        Text(
          "Real-time exchange rates based currency conversion. Built with modern technologies for the best user experience.",
          style: TextStyle(
            fontSize: 14.0,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}

class ColorTheme extends StatelessWidget {
  const ColorTheme({super.key, required this.userChoiceProvider});

  final UserChoiceProvider userChoiceProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => LinearGradient(
                colors: [
                  Colors.red,
                  Colors.orange,
                  Colors.green,
                  Colors.blue,
                  Colors.purple,
                  Colors.yellow,
                ],
              ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
              child: Icon(
                Icons.color_lens_outlined,
                size: 18.0,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8.0),
            Text(
              "Color Theme",
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: 10.0),
        Text(
          "Primary Color",
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
        SizedBox(height: 10.0),
        GridView.count(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          childAspectRatio: 3,
          crossAxisSpacing: 15,
          mainAxisSpacing: 12,
          children: userChoiceProvider.primaryColors.entries.map((color) {
            return GestureDetector(
              onTap: () {
                userChoiceProvider.updatePrimaryColor(color.key);
              },
              child: Container(
                decoration: BoxDecoration(
                  color: userChoiceProvider.primaryColorKey == color.key
                      ? Theme.of(context).colorScheme.primaryContainer
                      : Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(15.0),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(51),
                      blurRadius: 1.0,
                      offset: Offset(0, 0.1),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.circle,
                      color: color.value, // use the color from map
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      color.key,
                      style: TextStyle(
                        fontSize: 15.0,
                        fontWeight:
                            userChoiceProvider.primaryColorKey == color.key
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: userChoiceProvider.primaryColorKey == color.key
                            ? Colors.white
                            : Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 10.0),
        Text(
          "Choose your preferred accent color for buttons and highlights",
          style: TextStyle(
            fontSize: 14.0,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }
}

class Appearance extends StatelessWidget {
  const Appearance({super.key, required this.userChoiceProvider});

  final UserChoiceProvider userChoiceProvider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.wb_sunny_outlined, color: Colors.orange, size: 18.0),
            SizedBox(width: 8.0),
            Text(
              "Appearance",
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ],
        ),
        SizedBox(height: 10.0),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Theme",
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
                Text(
                  "Choose between light & dark mode",
                  style: TextStyle(
                    fontSize: 14.0,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            GestureDetector(
              onTap: () {
                userChoiceProvider.setDarkMode(!userChoiceProvider.isDark);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(50.0),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withAlpha(51),
                      blurRadius: 1.0,
                      offset: Offset(0, 0.1),
                    ),
                  ],
                ),

                child: Row(
                  children: [
                    Icon(
                      userChoiceProvider.isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                    SizedBox(width: 8.0),
                    Text(
                      userChoiceProvider.isDark ? "Light" : "Dark",
                      style: TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ItemContainer extends StatelessWidget {
  const ItemContainer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary.withAlpha(128),
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.0),
      width: double.infinity,
      child: child,
    );
  }
}
