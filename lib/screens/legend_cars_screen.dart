import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dealer_cars_screen.dart';

class LegendCarsScreen extends StatelessWidget {
  const LegendCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DealerCarsScreen(
      title: 'LEGEND CARS',
      accentColor: AppColors.neonOrange,
      section: DealerSection.legend,
    );
  }
}
