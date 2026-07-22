import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'dealer_cars_screen.dart';

class UsedCarsScreen extends StatelessWidget {
  const UsedCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DealerCarsScreen(
      title: 'USED CARS',
      accentColor: AppColors.neonPurple,
      section: DealerSection.used,
    );
  }
}
