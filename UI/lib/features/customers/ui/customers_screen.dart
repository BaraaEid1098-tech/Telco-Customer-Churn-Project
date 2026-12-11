import 'package:flutter/material.dart';

import '../../../core/routing/routes.dart';
import '../../../core/theming/app_colors.dart';

class CustomerItem {
  final String id;
  final String subtitle;
  final String riskLevel; // 'High', 'Medium', 'Low'

  const CustomerItem({
    required this.id,
    required this.subtitle,
    required this.riskLevel,
  });
}

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final int _selectedNavIndex = 1; // Customers tab is active
  String _selectedFilter = 'All'; // 'All', 'High', 'Medium', 'Low'
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<CustomerItem> _allCustomers = const [
    CustomerItem(
      id: 'Demo 001',
      subtitle: '91% · Month-to-month · 3 months',
      riskLevel: 'High',
    ),
    CustomerItem(
      id: 'Demo 002',
      subtitle: '84% · Fiber optic · 7 months',
      riskLevel: 'High',
    ),
    CustomerItem(
      id: 'Demo 003',
      subtitle: '64% · One year · 12 months',
      riskLevel: 'Medium',
    ),
    CustomerItem(
      id: 'Demo 004',
      subtitle: '12% · Two-year · 49 months',
      riskLevel: 'Low',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    if (index == _selectedNavIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, Routes.dashboardScreen);
        break;
      case 1:
        // Already on Customers
        break;
      case 2:
        Navigator.pushReplacementNamed(context, Routes.campaignsScreen);
        break;
      case 3:
        Navigator.pushReplacementNamed(context, Routes.reportsScreen);
        break;
    }
  }

  List<CustomerItem> get _filteredCustomers {
    return _allCustomers.where((customer) {
      final matchesFilter =
          _selectedFilter == 'All' ||
          customer.riskLevel.toLowerCase() == _selectedFilter.toLowerCase();
      final matchesSearch =
          _searchQuery.isEmpty ||
          customer.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          customer.subtitle.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();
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
                        'Customer list',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: ColorsManager.pine,
                          letterSpacing: -0.5,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Filter, review and segment by score',
                        style: TextStyle(
                          fontSize: 13,
                          color: ColorsManager.forest,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    tooltip: 'Import customers',
                    onPressed: () {
                      Navigator.pushNamed(context, Routes.datasetImportScreen);
                    },
                    icon: const Icon(
                      Icons.upload_file_outlined,
                      color: ColorsManager.pine,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),

            // Main Content Area (Ivory Background)
            Expanded(
              child: Container(
                color: ColorsManager.ivory,
                width: double.infinity,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info Banner (Amber / Yellow Box)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 14.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF4E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: ColorsManager.amber.withValues(alpha: 0.25),
                            width: 1.0,
                          ),
                        ),
                        child: const Text(
                          'Risk scores and customer IDs below are illustrative.',
                          style: TextStyle(
                            fontSize: 13,
                            color: ColorsManager.pine,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Search Input Box
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: ColorsManager.border.withValues(alpha: 0.5),
                            width: 1.0,
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16.0,
                          vertical: 2.0,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search,
                              color: ColorsManager.forest,
                              size: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                onChanged: (value) {
                                  setState(() {
                                    _searchQuery = value;
                                  });
                                },
                                decoration: const InputDecoration(
                                  hintText: 'Search by customer ID',
                                  hintStyle: TextStyle(
                                    fontSize: 14,
                                    color: ColorsManager.forest,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Filter Chips Row
                      Row(
                        children: [
                          _buildFilterChip('All'),
                          const SizedBox(width: 8),
                          _buildFilterChip('High'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Medium'),
                          const SizedBox(width: 8),
                          _buildFilterChip('Low'),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Customer Cards List
                      ..._filteredCustomers.map(
                        (customer) => Padding(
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
                                        customer.id,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: ColorsManager.pine,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        customer.subtitle,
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

  Widget _buildFilterChip(String filterName) {
    final bool isSelected = _selectedFilter == filterName;

    Color bgColor;
    Color textColor;

    if (isSelected) {
      bgColor = ColorsManager.pine;
      textColor = Colors.white;
    } else {
      switch (filterName) {
        case 'High':
          bgColor = ColorsManager.burgundy.withValues(alpha: 0.08);
          textColor = ColorsManager.burgundy;
          break;
        case 'Medium':
          bgColor = ColorsManager.amber.withValues(alpha: 0.15);
          textColor = ColorsManager.amber;
          break;
        case 'Low':
          bgColor = ColorsManager.mint.withValues(alpha: 0.3);
          textColor = ColorsManager.forest;
          break;
        case 'All':
        default:
          bgColor = ColorsManager.mint.withValues(alpha: 0.2);
          textColor = ColorsManager.pine;
          break;
      }
    }

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filterName;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            filterName,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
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
