import 'package:flutter/material.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theming/app_colors.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() {
      _selectedIndex = index;
    });

    switch (index) {
      case 0:
        // Already on Home / Dashboard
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
                        'Retention overview',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ColorsManager.pine,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'IBM Telco sample · historical data',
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
                      // Top Metric Cards Row
                      Row(
                        children: [
                          Expanded(
                            child: _buildMetricCard(
                              label: 'CUSTOMERS',
                              value: '7,043',
                              valueColor: ColorsManager.pine,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildMetricCard(
                              label: 'CHURNED',
                              value: '26.5%',
                              valueColor: ColorsManager.burgundy,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Hero Dark Green Card ("Observe • Explain • Act")
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: ColorsManager.pine,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Observe • Explain • Act',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.mint,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              '1,869 churned',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              '73.5% stayed in the source dataset',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Mint Progress Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: const LinearProgressIndicator(
                                value: 0.265,
                                minHeight: 8,
                                backgroundColor: ColorsManager.forest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  ColorsManager.mint,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Observed Churn Drivers Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ColorsManager.border.withValues(alpha: 0.8),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Observed churn drivers',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.pine,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Not causal • derived from EDA',
                              style: TextStyle(
                                fontSize: 12,
                                color: ColorsManager.forest,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Driver 1: Month-to-month
                            _buildDriverRow('Month-to-month', '42.7%', 0.427),
                            const SizedBox(height: 16),

                            // Driver 2: Electronic check
                            _buildDriverRow('Electronic check', '45.3%', 0.453),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Customers to Review Section Header
                      const Text(
                        'CUSTOMERS TO REVIEW • DEMO',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: ColorsManager.forest,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Customer Review Card
                      InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            Routes.customerDetailScreen,
                          );
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 14.0,
                          ),
                          decoration: BoxDecoration(
                            color: ColorsManager.burgundy.withValues(
                              alpha: 0.08,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: ColorsManager.burgundy.withValues(
                                alpha: 0.25,
                              ),
                              width: 1.2,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Demo 001',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: ColorsManager.pine,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Month-to-month · 91% example risk',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: ColorsManager.forest,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              // HIGH Vertical Risk Tag Badge
                              Column(
                                children: [
                                  _buildRiskChar('H'),
                                  _buildRiskChar('I'),
                                  _buildRiskChar('G'),
                                  _buildRiskChar('H'),
                                ],
                              ),
                            ],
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

      // Bottom Navigation Bar (White Background)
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

  Widget _buildDriverRow(String label, String percentage, double progress) {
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
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: ColorsManager.burgundy,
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
            valueColor: const AlwaysStoppedAnimation<Color>(
              ColorsManager.burgundy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRiskChar(String char) {
    return Text(
      char,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w900,
        color: ColorsManager.pine,
        height: 1.1,
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final bool isSelected = _selectedIndex == index;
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
