
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cet/models/item_service.dart';
import 'package:cet/screens/scanner_screen.dart';
import 'package:cet/screens/add_item_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  bool _sortExpiringFirst = true;
  String _selectedCategoryFilter = 'All';

  final List<String> _categories = [
    'All',
    'Dairy',
    'Produce',
    'Meat',
    'Snacks',
    'Beverages',
    'Pantry',
    'Other',
  ];

  void _scanAndAddItem(BuildContext context) async {
    final scannedCode = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ScannerScreen(),
      ),
    );

    if (scannedCode != null &&
        scannedCode.toString().isNotEmpty &&
        mounted) {
      final savedItemName = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddItemScreen(
            barcode: scannedCode.toString(),
          ),
        ),
      );

      if (savedItemName != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Added $savedItemName to inventory',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get the current application theme
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // Urgent expiration colors
    final urgentBackground = isDark
        ? const Color(0xFF382719)
        : Colors.orange.shade50;

    final urgentBorder = isDark
        ? Colors.orange.shade800
        : Colors.orange.shade200;

    final urgentText = isDark
        ? Colors.orange.shade200
        : Colors.orange.shade900;

    // Upcoming expiration colors
    final upcomingBackground = isDark
        ? const Color(0xFF383119)
        : Colors.amber.shade50;

    final upcomingBorder = isDark
        ? Colors.amber.shade800
        : Colors.amber.shade200;

    final upcomingText = isDark
        ? Colors.amber.shade200
        : Colors.amber.shade900;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      floatingActionButton: FloatingActionButton(
        onPressed: () => _scanAndAddItem(context),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        child: const Icon(Icons.add),
      ),

      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box('itemsBox').listenable(),
          builder: (context, box, _) {
            final allItems = ItemService.getItems();

            // 1. Filter items expiring in 14 days or less
            var upcomingItems = allItems.where((item) {
              final daysLeft = item['daysLeft'] as int;
              return daysLeft <= 14;
            }).toList();

            // 2. Apply category filter if selected
            if (_selectedCategoryFilter != 'All') {
              upcomingItems = upcomingItems
                  .where(
                    (item) =>
                        item['category'] ==
                        _selectedCategoryFilter,
                  )
                  .toList();
            }

            // 3. Sort by days left
            upcomingItems.sort((a, b) {
              final daysA = a['daysLeft'] as int;
              final daysB = b['daysLeft'] as int;

              return _sortExpiringFirst
                  ? daysA.compareTo(daysB)
                  : daysB.compareTo(daysA);
            });

            final urgentCount = allItems.where((item) {
              final daysLeft = item['daysLeft'] as int;
              return daysLeft <= 3 && daysLeft >= 0;
            }).length;

            final twoWeekCount = allItems.where((item) {
              final daysLeft = item['daysLeft'] as int;
              return daysLeft >= 4 && daysLeft <= 14;
            }).length;

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome heading
                  Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    'Focusing on items expiring within 2 weeks',
                    style: TextStyle(
                      fontSize: 15,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Summary Cards for 1-2 Week Window
                  Row(
                    children: [
                      // Urgent items card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: urgentBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: urgentBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.access_time,
                                color: urgentText,
                                size: 20,
                              ),

                              const SizedBox(height: 8),

                              Text(
                                '$urgentCount Urgent',
                                style: TextStyle(
                                  color: urgentText,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              Text(
                                '0-3 days left',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: urgentText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Upcoming items card
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: upcomingBackground,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: upcomingBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.date_range,
                                color: upcomingText,
                                size: 20,
                              ),

                              const SizedBox(height: 8),

                              Text(
                                '$twoWeekCount Next 2 Wks',
                                style: TextStyle(
                                  color: upcomingText,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),

                              Text(
                                '4-14 days left',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: upcomingText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Filter & Sort Control Row
                  Row(
                    children: [
                      // Category filter
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategoryFilter,
                              isExpanded: true,

                              dropdownColor:
                                  colorScheme.surfaceContainer,

                              icon: Icon(
                                Icons.filter_list,
                                size: 18,
                                color: colorScheme.onSurfaceVariant,
                              ),

                              items: _categories.map((category) {
                                return DropdownMenuItem(
                                  value: category,
                                  child: Text(
                                    category == 'All'
                                        ? 'All Categories'
                                        : category,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                );
                              }).toList(),

                              onChanged: (value) {
                                if (value != null) {
                                  setState(() {
                                    _selectedCategoryFilter = value;
                                  });
                                }
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // Sort button
                      InkWell(
                        onTap: () {
                          setState(() {
                            _sortExpiringFirst =
                                !_sortExpiringFirst;
                          });
                        },

                        borderRadius: BorderRadius.circular(12),

                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),

                          child: Row(
                            children: [
                              Icon(
                                _sortExpiringFirst
                                    ? Icons.arrow_upward
                                    : Icons.arrow_downward,
                                size: 18,
                                color: colorScheme.onPrimaryContainer,
                              ),

                              const SizedBox(width: 4),

                              Text(
                                _sortExpiringFirst
                                    ? 'Soonest'
                                    : 'Latest',
                                style: TextStyle(
                                  color:
                                      colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Expiring Soon heading
                  Text(
                    'Expiring Soon (1-2 Weeks)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Food item list
                  Expanded(
                    child: upcomingItems.isEmpty
                        ? Center(
                            child: Text(
                              'No items expiring in the next 2 weeks!',
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : ListView.builder(
                            itemCount: upcomingItems.length,
                            itemBuilder: (context, index) {
                              final item = upcomingItems[index];

                              final daysLeft =
                                  item['daysLeft'] as int;

                              final isUrgent =
                                  daysLeft <= 3 && daysLeft >= 0;

                              return Container(
                                margin: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                padding: const EdgeInsets.all(12),

                                decoration: BoxDecoration(
                                  color: isUrgent
                                      ? urgentBackground
                                      : colorScheme.surfaceContainerLow,

                                  borderRadius:
                                      BorderRadius.circular(12),

                                  border: Border.all(
                                    color: isUrgent
                                        ? urgentBorder
                                        : colorScheme.outlineVariant,
                                  ),
                                ),

                                child: Row(
                                  children: [
                                    // Food item icon
                                    Container(
                                      width: 44,
                                      height: 44,

                                      decoration: BoxDecoration(
                                        color: colorScheme.surface,

                                        borderRadius:
                                            BorderRadius.circular(8),

                                        border: Border.all(
                                          color:
                                              colorScheme.outlineVariant,
                                        ),
                                      ),

                                      child: Icon(
                                        Icons.kitchen,
                                        color: isUrgent
                                            ? urgentText
                                            : colorScheme.onSurfaceVariant,
                                      ),
                                    ),

                                    const SizedBox(width: 14),

                                    // Food item information
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'].toString(),
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: colorScheme.onSurface,
                                            ),
                                          ),

                                          const SizedBox(height: 2),

                                          Text(
                                            '${item['category']} • ${item['time']}',
                                            style: TextStyle(
                                              fontSize: 13,

                                              color: isUrgent
                                                  ? urgentText
                                                  : colorScheme
                                                      .onSurfaceVariant,

                                              fontWeight: isUrgent
                                                  ? FontWeight.w500
                                                  : FontWeight.normal,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
