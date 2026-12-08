
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:cet/models/item_service.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  List _getEventsForDay(DateTime day, List allItems) {
    final targetDateStr = DateFormat('yyyy-MM-dd').format(day);

    return allItems
        .where((item) => item['date'] == targetDateStr)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    // Get the current application theme
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final formattedSelectedDate = _selectedDay != null
        ? DateFormat('MMMM d').format(_selectedDay!)
        : '';

    return Scaffold(
      backgroundColor: colorScheme.surface,

      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: Hive.box('itemsBox').listenable(),
          builder: (context, box, _) {
            final allItems = ItemService.getItems();

            final selectedEvents = _selectedDay != null
                ? _getEventsForDay(_selectedDay!, allItems)
                : [];

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =========================
                // CALENDAR
                // =========================

                TableCalendar(
                  firstDay: DateTime.utc(2024, 1, 1),
                  lastDay: DateTime.utc(2030, 12, 31),
                  focusedDay: _focusedDay,
                  calendarFormat: _calendarFormat,

                  selectedDayPredicate: (day) =>
                      isSameDay(_selectedDay, day),

                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = selectedDay;
                      _focusedDay = focusedDay;
                    });
                  },

                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },

                  onPageChanged: (focusedDay) {
                    _focusedDay = focusedDay;
                  },

                  eventLoader: (day) =>
                      _getEventsForDay(day, allItems),

                  // Calendar date styling
                  calendarStyle: CalendarStyle(
                    // Regular dates
                    defaultTextStyle: TextStyle(
                      color: colorScheme.onSurface,
                    ),

                    // Weekend dates
                    weekendTextStyle: TextStyle(
                      color: colorScheme.onSurface,
                    ),

                    // Dates outside the current month
                    outsideTextStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.5),
                    ),

                    // Disabled dates
                    disabledTextStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.4),
                    ),

                    // Today's date
                    todayDecoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),

                    todayTextStyle: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),

                    // Selected date
                    selectedDecoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),

                    selectedTextStyle: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),

                    // Food expiration event markers
                    markerDecoration: BoxDecoration(
                      color: isDark
                          ? Colors.brown.shade200
                          : Colors.brown.shade400,
                      shape: BoxShape.circle,
                    ),
                  ),

                  // Month and navigation arrows
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: false,

                    titleTextStyle: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),

                    leftChevronIcon: Icon(
                      Icons.chevron_left,
                      color: colorScheme.onSurface,
                    ),

                    rightChevronIcon: Icon(
                      Icons.chevron_right,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  // Days of the week
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),

                    weekendStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                Divider(
                  height: 24,
                  color: colorScheme.outlineVariant,
                ),

                // =========================
                // SELECTED DATE INFORMATION
                // =========================

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                  ),

                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,

                    children: [
                      Text(
                        formattedSelectedDate,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),

                      Text(
                        '${selectedEvents.length} items',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // =========================
                // EXPIRING FOOD ITEMS
                // =========================

                Expanded(
                  child: selectedEvents.isEmpty
                      ? Center(
                          child: Text(
                            'No items expiring on this date',
                            style: TextStyle(
                              color:
                                  colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )

                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20.0,
                          ),

                          itemCount: selectedEvents.length,

                          itemBuilder: (context, index) {
                            final item = selectedEvents[index];

                            return Container(
                              margin: const EdgeInsets.only(
                                bottom: 10,
                              ),

                              padding: const EdgeInsets.all(12),

                              decoration: BoxDecoration(
                                color:
                                    colorScheme.surfaceContainerLow,

                                borderRadius:
                                    BorderRadius.circular(12),

                                border: Border.all(
                                  color: colorScheme.outlineVariant,
                                ),
                              ),

                              child: Row(
                                children: [
                                  // Food item icon
                                  Container(
                                    width: 40,
                                    height: 40,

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
                                      Icons.fastfood,
                                      color:
                                          colorScheme.onSurfaceVariant,
                                      size: 20,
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
                                            fontWeight:
                                                FontWeight.bold,
                                            color:
                                                colorScheme.onSurface,
                                          ),
                                        ),

                                        const SizedBox(height: 2),

                                        Text(
                                          item['time'].toString(),
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: colorScheme
                                                .onSurfaceVariant,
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
            );
          },
        ),
      ),
    );
  }
}
