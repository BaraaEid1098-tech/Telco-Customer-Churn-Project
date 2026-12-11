import 'package:flutter/material.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theming/app_colors.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final int _selectedNavIndex = 3; // Reports tab active

  void _onItemTapped(int index) {
    if (index == _selectedNavIndex) return;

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
        // Already on Reports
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
                        'Baseline reports',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ColorsManager.pine,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Observed test results · not deployment',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorsManager.forest,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () {
                      Navigator.pushNamed(context, Routes.settingsScreen);
                    },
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
                      // Model Metrics Grid (2x2)
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              label: 'ROC-AUC',
                              value: '0.842',
                              valueColor: ColorsManager.pine,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              label: 'RECALL',
                              value: '0.786',
                              valueColor: ColorsManager.pine,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              label: 'PRECISION',
                              value: '0.507',
                              valueColor: ColorsManager.burgundy,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              label: 'F1 SCORE',
                              value: '0.616',
                              valueColor: ColorsManager.pine,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Target Balance Card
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
                              'Target balance',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.pine,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'No churn vs churn in source sample',
                              style: TextStyle(
                                fontSize: 12,
                                color: ColorsManager.forest,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Stayed Bar
                            _buildBalanceBar(
                              'Stayed',
                              '73.5%',
                              0.735,
                              ColorsManager.pine,
                            ),
                            const SizedBox(height: 16),

                            // Churned Bar
                            _buildBalanceBar(
                              'Churned',
                              '26.5%',
                              0.265,
                              ColorsManager.burgundy,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Single Snapshot Card (Amber Box)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ColorsManager.amber.withValues(alpha: 0.25),
                            width: 1.0,
                          ),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Single snapshot',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.burgundy,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              'No time-labeled 30/60-day forecasting. Validate further before production.',
                              style: TextStyle(
                                fontSize: 13,
                                color: ColorsManager.pine,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Next Action Button -> Workspace Settings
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
                            Navigator.pushNamed(context, Routes.settingsScreen);
                          },
                          child: const Text(
                            'Next: Workspace settings',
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

  Widget _buildMetricCard({
    required String label,
    required String value,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: ColorsManager.border.withValues(alpha: 0.8),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.6,
              color: ColorsManager.forest,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceBar(
    String label,
    String percentage,
    double progress,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: ColorsManager.ink,
              ),
            ),
            Text(
              percentage,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: ColorsManager.mint.withValues(alpha: 0.25),
            valueColor: AlwaysStoppedAnimation<Color>(color),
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
