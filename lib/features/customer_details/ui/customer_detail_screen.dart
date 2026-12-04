import 'package:flutter/material.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theming/app_colors.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key});

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  final int _selectedNavIndex = 1; // Customers tab active

  void _onItemTapped(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, Routes.dashboardScreen);
        break;
      case 1:
        Navigator.pushReplacementNamed(context, Routes.customersScreen);
        break;
      case 2:
        Navigator.pushReplacementNamed(context, Routes.campaignsScreen);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, Routes.reportsScreen);
        break;
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top White Header Area
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Demo 001',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ColorsManager.pine,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Customer snapshot · illustrative',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorsManager.forest,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.more_horiz,
                      color: ColorsManager.pine,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            // Main Content Area (Ivory Background Container)
            Expanded(
              child: Container(
                color: ColorsManager.ivory,
                width: double.infinity,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Hero Churn Score Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: ColorsManager.burgundy.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ColorsManager.burgundy.withValues(
                              alpha: 0.25,
                            ),
                            width: 1.2,
                          ),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ILLUSTRATIVE CHURN SCORE',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: ColorsManager.burgundy,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              '91%',
                              style: TextStyle(
                                fontSize: 42,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.burgundy,
                                height: 1.0,
                              ),
                            ),
                            SizedBox(height: 16),
                            Text(
                              'HIGH RISK',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                                color: ColorsManager.burgundy,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Account Signals Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ColorsManager.border.withValues(alpha: 0.6),
                            width: 1.0,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Account signals',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.pine,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Feature values are demonstration data',
                              style: TextStyle(
                                fontSize: 12,
                                color: ColorsManager.forest,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Signal Rows
                            _buildSignalRow('Contract', 'Month-to-month'),
                            const SizedBox(height: 14),
                            _buildSignalRow('Tenure', '3 months'),
                            const SizedBox(height: 14),
                            _buildSignalRow('Service', 'Fiber optic'),
                            const SizedBox(height: 14),
                            _buildSignalRow('Payment', 'Electronic check'),
                            const SizedBox(height: 14),
                            _buildSignalRow('Charges', '\$92.40 / month'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Suggested Next Step Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: ColorsManager.mint.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ColorsManager.mint.withValues(alpha: 0.4),
                            width: 1.0,
                          ),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Suggested next step',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.pine,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'Analyst review of the plan and support needs.',
                              style: TextStyle(
                                fontSize: 13,
                                color: ColorsManager.forest,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Explain Prediction Primary Action Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: ColorsManager.pine,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              Routes.explainabilityScreen,
                            );
                          },
                          child: const Text(
                            'Explain prediction',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(
              color: ColorsManager.border.withValues(alpha: 0.6),
              width: 1.0,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(index: 0, icon: Icons.home_outlined, label: 'Home'),
            _buildNavItem(
              index: 1,
              icon: Icons.tune_outlined,
              label: 'Customers',
            ),
            _buildNavItem(
              index: 2,
              icon: Icons.crop_square_outlined,
              label: 'Campaigns',
            ),
            _buildNavItem(
              index: 3,
              icon: Icons.bar_chart_outlined,
              label: 'Reports',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSignalRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: ColorsManager.ink,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: ColorsManager.pine,
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = _selectedNavIndex == index;
    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: isSelected
            ? BoxDecoration(
                color: ColorsManager.mint.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(16),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? ColorsManager.pine : ColorsManager.forest,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? ColorsManager.pine : ColorsManager.forest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
