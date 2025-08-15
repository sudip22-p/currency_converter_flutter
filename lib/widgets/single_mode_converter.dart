import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/utils/currency_list.dart';

class SingleModeConverter extends StatefulWidget {
  const SingleModeConverter({super.key});

  @override
  State<SingleModeConverter> createState() => _SingleModeConverterState();
}

class _SingleModeConverterState extends State<SingleModeConverter> {
  @override
  Widget build(BuildContext context) {
    final userChoiceProvider = context.watch<UserChoiceProvider>();
    String convertFrom = userChoiceProvider.primaryCurrency;
    String convertTo = userChoiceProvider.primaryCurrency;
    return Column(
      children: [
        Text("Convert Currency"),
        Text("Get real-time exchange rates"),
        DropDownCurrency(
          items: currencyNames,
          defaultValue: convertFrom,
          label: "From",
          onChanged: (newValue) {
            setState(() {
              convertFrom = newValue;
            });
          },
        ),
        DropDownCurrency(
          items: currencyNames,
          defaultValue: convertTo,
          label: "To",
          onChanged: (newValue) {
            setState(() {
              convertTo = newValue;
            });
          },
        ),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: userChoiceProvider.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                HeroIcon(
                  HeroIcons.calculator,
                  style: HeroIconStyle
                      .outline, // Outlined icons are used by default.
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 15.0),
                const Text(
                  "Convert Currency",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class DropDownCurrency extends StatelessWidget {
  const DropDownCurrency({
    super.key,
    required this.items,
    required this.defaultValue,
    required this.label,
    required this.onChanged,
  });
  final List<String> items;
  final String defaultValue;
  final String label;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 16),
        ),
        DropdownButton(
          value: defaultValue,
          items: items.map((item) {
            return DropdownMenuItem(value: item, child: Text(item));
          }).toList(),
          onChanged: (value) {
            onChanged(value.toString());
          },
        ),
      ],
    );
  }
}
