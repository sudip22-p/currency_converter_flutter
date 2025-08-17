import 'package:flutter/material.dart';
import 'package:heroicons/heroicons.dart';
import 'package:provider/provider.dart';
import 'package:currency_converter_v2/provider/user_choice_provider.dart';
import 'package:currency_converter_v2/widgets/currency_drop_down.dart';

class SingleModeConverter extends StatefulWidget {
  const SingleModeConverter({super.key});

  @override
  State<SingleModeConverter> createState() => _SingleModeConverterState();
}

class _SingleModeConverterState extends State<SingleModeConverter> {
  late String convertFrom = '';
  late String convertTo = '';
  @override
  void initState() {
    super.initState();
    final userChoiceProvider = context.read<UserChoiceProvider>();
    convertFrom = userChoiceProvider.primaryCurrency;
    convertTo = userChoiceProvider.defaultBaseCurrency;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.0, vertical: 50.0),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.all(Radius.circular(10.0)),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onPrimary,
            blurRadius: 1.0,
            offset: Offset(0, 0.1),
          ),
        ],
      ),
      padding: EdgeInsets.all(20.0),
      child: Column(
        children: [
          Text(
            "Convert Currency",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          SizedBox(height: 8.0),
          Text(
            "Get real-time exchange rates",
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 20.0),
          DropDownCurrency(
            defaultValue: convertFrom,
            label: "From",
            onChanged: (newValue) {
              setState(() {
                convertFrom = newValue;
              });
            },
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Amount',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              SizedBox(height: 8.0),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 15.0, vertical: 3.0),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(7),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.onPrimary,
                      blurRadius: 1.0,
                      offset: Offset(0, 0.1),
                    ),
                  ],
                ),
                child: TextField(
                  // controller: TextEditingController(text: "0.00"),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: "0.00",
                    hintStyle: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(
                        context,
                      ).colorScheme.onPrimary.withOpacity(0.7),
                    ),
                    filled: true,
                    isDense: true,
                    fillColor: Theme.of(context).colorScheme.secondaryContainer,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    suffixIcon: Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: Text(
                        "\$",
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onPrimary,
                        ),
                      ),
                    ),
                    suffixIconConstraints: BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.0),
            ],
          ),
          //swap icon here
          IconButton(
            icon: Container(
              padding: EdgeInsets.all(7.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.0,
                ),
              ),
              child: Icon(Icons.swap_vert, color: Colors.white, size: 25.0),
            ),
            onPressed: () {
              setState(() {
                String temp = convertFrom;
                convertFrom = convertTo;
                convertTo = temp;
              });
            },
          ),
          DropDownCurrency(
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
              backgroundColor: Theme.of(context).colorScheme.primary,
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
      ),
    );
  }
}
