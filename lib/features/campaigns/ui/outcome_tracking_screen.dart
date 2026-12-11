import 'package:flutter/material.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theming/app_colors.dart';

class ActivityItem {
  final String title;
  final String subtitle;

  const ActivityItem({required this.title, required this.subtitle});
}

class OutcomeTrackingScreen extends StatefulWidget {
  const OutcomeTrackingScreen({super.key});

  @override
  State<OutcomeTrackingScreen> createState() => _OutcomeTrackingScreenState();
}

class _OutcomeTrackingScreenState extends State<OutcomeTrackingScreen> {
  final int _selectedNavIndex = 2; // Campaigns tab active

  final List<ActivityItem> _activities = const [
    ActivityItem(title: 'Demo 001', subtitle: 'Support call · Pending'),
    ActivityItem(title: 'Demo 002', subtitle: 'Offer review · Accepted'),
    ActivityItem(title: 'Demo 003', subtitle: 'Billing email · No reply'),
  ];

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
                        'Outcome tracking',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ColorsManager.pine,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Build a feedback loop with verified labels',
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
                      // Disclaimer Warning Banner (Amber / Yellow Box)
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
                        child: const Text(
                          'Do not interpret demo outcomes as evidence that a campaign caused retention.',
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: ColorsManager.pine,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Recorded Outcomes Card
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
                              'Recorded outcomes',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.pine,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Live counts require operational data',
                              style: TextStyle(
                                fontSize: 12,
                                color: ColorsManager.forest,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Text(
                                        '—',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: ColorsManager.pine,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Responses',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: ColorsManager.pine,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: Row(
                                    children: [
                                      const Text(
                                        '—',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: ColorsManager.pine,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Retained',
                                          style: TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: ColorsManager.pine,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ILLUSTRATIVE ACTIVITY Header
                      const Text(
                        'ILLUSTRATIVE ACTIVITY',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                          color: ColorsManager.forest,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Illustrative Activity Cards
                      ..._activities.map(
                        (activity) => Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                Routes.customerDetailScreen,
                              );
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16.0,
                                vertical: 16.0,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: ColorsManager.border.withValues(
                                    alpha: 0.6,
                                  ),
                                  width: 1.0,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        activity.title,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: ColorsManager.pine,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        activity.subtitle,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: ColorsManager.forest,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: ColorsManager.pine,
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),

                      // Evidence-driven Iteration Box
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
                              'Evidence-driven iteration',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: ColorsManager.pine,
                              ),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Score → Review → Act → Record → Validate',
                              style: TextStyle(
                                fontSize: 13,
                                color: ColorsManager.forest,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Next Action Button -> Baseline Reports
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
                            Navigator.pushNamed(context, Routes.reportsScreen);
                          },
                          child: const Text(
                            'Next: Baseline reports',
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
