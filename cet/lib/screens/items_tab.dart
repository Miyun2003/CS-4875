
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:cet/models/item_service.dart';

class ItemsTab extends StatefulWidget {
  const ItemsTab({super.key});

  @override
  State<ItemsTab> createState() => _ItemsTabState();
}

class _ItemsTabState extends State<ItemsTab> {
  final TextEditingController _searchController =
      TextEditingController();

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get the current application theme
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box('itemsBox').listenable(),

          builder: (context, box, _) {
            final allItems = ItemService.getItems();

            // 1. Filter by search text
            var displayItems = allItems.where((item) {
              final name =
                  item['name'].toString().toLowerCase();

              final category =
                  item['category'].toString().toLowerCase();

              final query =
                  _searchController.text.toLowerCase();

              return name.contains(query) ||
                  category.contains(query);
            }).toList();

            // 2. Filter by Category dropdown
            if (_selectedCategoryFilter != 'All') {
              displayItems = displayItems
                  .where(
                    (item) =>
                        item['category'] ==
                        _selectedCategoryFilter,
                  )
                  .toList();
            }

            // 3. Sort by daysLeft
            displayItems.sort((a, b) {
              final daysA = a['daysLeft'] as int;
              final daysB = b['daysLeft'] as int;

              return _sortExpiringFirst
                  ? daysA.compareTo(daysB)
                  : daysB.compareTo(daysA);
            });

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20.0),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      // =========================
                      // PAGE HEADING
                      // =========================

                      Text(
                        'All Items',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${allItems.length} total items in inventory',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // =========================
                      // SEARCH BAR
                      // =========================

                      TextField(
                        controller: _searchController,

                        onChanged: (value) {
                          setState(() {});
                        },

                        style: TextStyle(
                          color: colorScheme.onSurface,
                        ),

                        cursorColor: colorScheme.primary,

                        decoration: InputDecoration(
                          hintText:
                              'Search items or categories...',

                          hintStyle: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                          ),

                          prefixIcon: Icon(
                            Icons.search,
                            color: colorScheme.onSurfaceVariant,
                          ),

                          filled: true,

                          fillColor:
                              colorScheme.surfaceContainerLow,

                          contentPadding:
                              const EdgeInsets.symmetric(
                            vertical: 0,
                            horizontal: 16,
                          ),

                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide: BorderSide(
                              color: colorScheme.outlineVariant,
                            ),
                          ),

                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide: BorderSide(
                              color: colorScheme.outlineVariant,
                            ),
                          ),

                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(12),

                            borderSide: BorderSide(
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // =========================
                      // CATEGORY FILTER & SORT
                      // =========================

                      Row(
                        children: [
                          // Category dropdown
                          Expanded(
                            child: Container(
                              height: 48,

                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),

                              decoration: BoxDecoration(
                                color: colorScheme
                                    .surfaceContainerLow,

                                borderRadius:
                                    BorderRadius.circular(12),

                                border: Border.all(
                                  color:
                                      colorScheme.outlineVariant,
                                ),
                              ),

                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedCategoryFilter,
                                  isExpanded: true,

                                  dropdownColor: colorScheme
                                      .surfaceContainer,

                                  icon: Icon(
                                    Icons.filter_list,
                                    size: 18,
                                    color: colorScheme
                                        .onSurfaceVariant,
                                  ),

                                  items: _categories.map(
                                    (category) {
                                      return DropdownMenuItem(
                                        value: category,

                                        child: Text(
                                          category == 'All'
                                              ? 'All Categories'
                                              : category,

                                          style: TextStyle(
                                            fontSize: 14,
                                            color:
                                                colorScheme.onSurface,
                                          ),
                                        ),
                                      );
                                    },
                                  ).toList(),

                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() {
                                        _selectedCategoryFilter =
                                            value;
                                      });
                                    }
                                  },
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 10),

                          // Sort toggle button
                          InkWell(
                            onTap: () {
                              setState(() {
                                _sortExpiringFirst =
                                    !_sortExpiringFirst;
                              });
                            },

                            borderRadius:
                                BorderRadius.circular(12),

                            child: Container(
                              height: 48,

                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),

                              decoration: BoxDecoration(
                                color:
                                    colorScheme.primaryContainer,

                                borderRadius:
                                    BorderRadius.circular(12),

                                border: Border.all(
                                  color:
                                      colorScheme.outlineVariant,
                                ),
                              ),

                              child: Row(
                                children: [
                                  Icon(
                                    _sortExpiringFirst
                                        ? Icons.arrow_upward
                                        : Icons.arrow_downward,

                                    size: 18,

                                    color: colorScheme
                                        .onPrimaryContainer,
                                  ),

                                  const SizedBox(width: 4),

                                  Text(
                                    _sortExpiringFirst
                                        ? 'Soonest'
                                        : 'Latest',

                                    style: TextStyle(
                                      color: colorScheme
                                          .onPrimaryContainer,

                                      fontWeight:
                                          FontWeight.bold,

                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // =========================
                // INVENTORY LIST
                // =========================

                Expanded(
                  child: displayItems.isEmpty
                      ? Center(
                          child: Text(
                            'No matching items found',

                            style: TextStyle(
                              color:
                                  colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )

                      : ListView.builder(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 20.0,
                          ),

                          itemCount: displayItems.length,

                          itemBuilder: (context, index) {
                            final item = displayItems[index];

                            return Container(
                              margin: const EdgeInsets.only(
                                bottom: 10,
                              ),

                              padding: const EdgeInsets.all(12),

                              decoration: BoxDecoration(
                                color: colorScheme
                                    .surfaceContainerLow,

                                borderRadius:
                                    BorderRadius.circular(12),

                                border: Border.all(
                                  color:
                                      colorScheme.outlineVariant,
                                ),
                              ),

                              child: Row(
                                children: [
                                  // Inventory item icon
                                  Container(
                                    width: 45,
                                    height: 45,

                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,

                                      borderRadius:
                                          BorderRadius.circular(8),

                                      border: Border.all(
                                        color: colorScheme
                                            .outlineVariant,
                                      ),
                                    ),

                                    child: Icon(
                                      Icons.inventory_2_outlined,

                                      color: colorScheme
                                          .onSurfaceVariant,
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  // Item information
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [
                                        Text(
                                          item['name'].toString(),

                                          style: TextStyle(
                                            fontSize: 16,

                                            fontWeight:
                                                FontWeight.bold,

                                            color:
                                                colorScheme.onSurface,
                                          ),
                                        ),

                                        const SizedBox(height: 2),

                                        Text(
                                          '${item['category']} • ${item['time']}',

                                          style: TextStyle(
                                            fontSize: 13,

                                            color: colorScheme
                                                .onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Delete item button
                                  IconButton(
                                    icon: Icon(
                                      Icons.delete_outline,

                                      color: colorScheme
                                          .onSurfaceVariant,
                                    ),

                                    tooltip: 'Delete item',

                                    onPressed: () {
                                      final realIndex =
                                          allItems.indexWhere(
                                        (element) =>
                                            element['name'] ==
                                                item['name'] &&
                                            element['date'] ==
                                                item['date'],
                                      );

                                      if (realIndex != -1) {
                                        ItemService.deleteItem(
                                          realIndex,
                                        );

                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Removed ${item['name']} from inventory',
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
