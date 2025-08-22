import 'package:flutter/material.dart';

class CurrencyLoadingScreen extends StatelessWidget {
  const CurrencyLoadingScreen({super.key});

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
      padding: EdgeInsets.all(40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Animated currency icon
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: Duration(seconds: 2),
            builder: (context, value, child) {
              return Transform.rotate(
                angle: value * 2 * 3.14159, // Full rotation
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withAlpha(30),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.currency_exchange,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              );
            },
          ),
          
          SizedBox(height: 30),
          
          // Loading text
          Text(
            "Fetching Currency Data",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          
          SizedBox(height: 12),
          
          Text(
            "Loading currencies from around the world...",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onPrimary.withAlpha(180),
              fontWeight: FontWeight.w400,
            ),
          ),
          
          SizedBox(height: 30),
          
          // Animated progress indicator
          SizedBox(
            width: 200,
            child: LinearProgressIndicator(
              backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(50),
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          
          SizedBox(height: 20),
          
          // Fun loading messages
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: 3),
            duration: Duration(seconds: 3),
            builder: (context, value, child) {
              final messages = [
                "🌍 Gathering global currencies...",
                "🏦 Connecting to financial data...",
                "💱 Preparing exchange rates...",
                "✨ Almost ready!"
              ];
              return Text(
                messages[value % messages.length],
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
