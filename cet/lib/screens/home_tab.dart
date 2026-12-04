import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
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
      MaterialPageRoute(builder: (context) => const ScannerScreen()),
    );

    if (scannedCode != null && scannedCode.toString().isNotEmpty && mounted) {
      final savedItemName = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AddItemScreen(barcode: scannedCode.toString()),
        ),
      );

      if (savedItemName != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Added $savedItemName to inventory')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _scanAndAddItem(context),
        backgroundColor: Colors.green.shade800,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box('itemsBox').listenable(),
          builder: (context, box, _) {
            final allItems = ItemService.getItems();

            // 1. Strict 1-2 week window filter (Items expiring in 14 days or less)
            var upcomingItems = allItems.where((item) {
              final daysLeft = item['daysLeft'] as int;
              return daysLeft <= 14;
            }).toList();

            // 2. Apply category filter if selected
            if (_selectedCategoryFilter != 'All') {
              upcomingItems = upcomingItems.where((item) => item['category'] == _selectedCategoryFilter).toList();
            }

            // 3. Sort by days left
            upcomingItems.sort((a, b) {
              final daysA = a['daysLeft'] as int;
              final daysB = b['daysLeft'] as int;
              return _sortExpiringFirst ? daysA.compareTo(daysB) : daysB.compareTo(daysA);
            });

            final urgentCount = allItems.where((item) => (item['daysLeft'] as int) <= 3 && (item['daysLeft'] as int) >= 0).length;
            final twoWeekCount = allItems.where((item) => (item['daysLeft'] as int) >= 4 && (item['daysLeft'] as int) <= 14).length;

            return Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Focusing on items expiring within 2 weeks',
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 16),

                  // Summary Cards for 1-2 Week Window
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.access_time, color: Colors.orange.shade800, size: 20),
                              const SizedBox(height: 8),
                              Text(
                                '$urgentCount Urgent',
                                style: TextStyle(
                                  color: Colors.orange.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const Text('0-3 days left', style: TextStyle(fontSize: 12, color: Colors.grey)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.date_range, color: Colors.amber.shade800, size: 20),
                              const SizedBox(height: 8),
                              Text(
                                '$twoWeekCount Next 2 Wks',
                                style: TextStyle(
                                  color: Colors.amber.shade900,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const Text('4-14 days left', style: TextStyle(fontSize: 12, color: Colors.grey)),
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
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedCategoryFilter,
                              isExpanded: true,
                              icon: const Icon(Icons.filter_list, size: 18, color: Colors.grey),
                              items: _categories.map((category) {
                                return DropdownMenuItem(
                                  value: category,
                                  child: Text(
                                    category == 'All' ? 'All Categories' : category,
                                    style: const TextStyle(fontSize: 14, color: Colors.black87),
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
                      InkWell(
                        onTap: () {
                          setState(() {
                            _sortExpiringFirst = !_sortExpiringFirst;
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 48,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.green.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                _sortExpiringFirst ? Icons.arrow_upward : Icons.arrow_downward,
                                size: 18,
                                color: Colors.green.shade800,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _sortExpiringFirst ? 'Soonest' : 'Latest',
                                style: TextStyle(
                                  color: Colors.green.shade800,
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

                  const Text(
                    'Expiring Soon (1-2 Weeks)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // List View
                  Expanded(
                    child: upcomingItems.isEmpty
                        ? Center(
                            child: Text(
                              'No items expiring in the next 2 weeks!',
                              style: TextStyle(color: Colors.grey.shade500),
                            ),
                          )
                        : ListView.builder(
                            itemCount: upcomingItems.length,
                            itemBuilder: (context, index) {
                              final item = upcomingItems[index];
                              final daysLeft = item['daysLeft'] as int;
                              final isUrgent = daysLeft <= 3 && daysLeft >= 0;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isUrgent ? Colors.orange.shade50.withOpacity(0.3) : Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isUrgent ? Colors.orange.shade200 : Colors.grey.shade200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.grey.shade200),
                                      ),
                                      child: Icon(
                                        Icons.kitchen,
                                        color: isUrgent ? Colors.orange.shade800 : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'].toString(),
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${item['category']} • ${item['time']}',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: isUrgent ? Colors.orange.shade800 : Colors.grey.shade600,
                                              fontWeight: isUrgent ? FontWeight.w500 : FontWeight.normal,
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