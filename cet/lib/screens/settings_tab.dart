
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class SettingsTab extends StatefulWidget {
  const SettingsTab({super.key});

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  final Box _settingsBox = Hive.box('settingsBox');

  late bool _notificationsEnabled;
  late int _reminderDays;
  late String _appearance;
  late String _storageLocation;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();

    // Load saved preferences
    _notificationsEnabled = _settingsBox.get(
      'notificationsEnabled',
      defaultValue: true,
    );

    _reminderDays = _settingsBox.get(
      'reminderDays',
      defaultValue: 3,
    );

    // Default appearance is Light mode
    _appearance = _settingsBox.get(
      'appearance',
      defaultValue: 'Light',
    );

    _storageLocation = _settingsBox.get(
      'storageLocation',
      defaultValue: 'Fridge',
    );

    _reminderTime = TimeOfDay(
      hour: _settingsBox.get(
        'reminderHour',
        defaultValue: 9,
      ),
      minute: _settingsBox.get(
        'reminderMinute',
        defaultValue: 0,
      ),
    );
  }

  // Select reminder time
  Future<void> _selectReminderTime() async {
    final TimeOfDay? selectedTime = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );

    if (selectedTime == null || !mounted) return;

    setState(() {
      _reminderTime = selectedTime;
    });

    await _settingsBox.putAll({
      'reminderHour': selectedTime.hour,
      'reminderMinute': selectedTime.minute,
    });
  }

  // Reset all preferences
  Future<void> _resetPreferences() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Preferences?'),
        content: const Text(
          'This will restore all settings to their default '
          'values. Your saved food items will not be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _notificationsEnabled = true;
      _reminderDays = 3;
      _appearance = 'Light';
      _storageLocation = 'Fridge';
      _reminderTime = const TimeOfDay(
        hour: 9,
        minute: 0,
      );
    });

    await _settingsBox.putAll({
      'notificationsEnabled': true,
      'reminderDays': 3,
      'appearance': 'Light',
      'storageLocation': 'Fridge',
      'reminderHour': 9,
      'reminderMinute': 0,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preferences have been reset.'),
      ),
    );
  }

  // Help and frequently asked questions
  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & FAQ'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'How do I add an item?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'Scan a barcode or manually enter the item '
                'name and expiration date.',
              ),

              SizedBox(height: 16),

              Text(
                'How do I track expiration dates?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'Use the Calendar and Items tabs to view '
                'your saved food items and expiration dates.',
              ),

              SizedBox(height: 16),

              Text(
                'How do I change reminder preferences?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'Use the Notifications section in Settings '
                'to choose your preferred reminder days '
                'and time. Automatic notifications are '
                'not available yet.',
              ),

              SizedBox(height: 16),

              Text(
                'How do I change the app theme?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'Go to Settings and select Light, Dark, '
                'or System under Appearance. '
                'Light mode is the default appearance.',
              ),

              SizedBox(height: 16),

              Text(
                'Will resetting preferences delete my food?',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'No. Resetting preferences only restores '
                'your settings to their default values. '
                'Your saved food items will remain unchanged.',
              ),
            ],
          ),
        ),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // About Fresh Guard
  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'Fresh Guard',
      applicationVersion: '1.0.0',

      applicationIcon: Icon(
        Icons.eco,
        color: Theme.of(context).colorScheme.primary,
        size: 48,
      ),

      children: const [
        Text(
          'Fresh Guard helps users track food '
          'expiration dates, reduce food waste, '
          'and manage their household food inventory.',
        ),

        SizedBox(height: 16),

        Text(
          'CS 4875 - Human-Centered Computing',
        ),

        Text('Team 7 - Fresh Guard'),
      ],
    );
  }

  // Section heading
  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),

      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),

      body: ListView(
        padding: const EdgeInsets.all(12),

        children: [
          // =========================
          // NOTIFICATIONS
          // =========================

          _sectionTitle('NOTIFICATIONS'),

          Card(
            child: Column(
              children: [
                // Enable or disable reminders
                SwitchListTile(
                  secondary: const Icon(
                    Icons.notifications_outlined,
                  ),

                  title: const Text(
                    'Expiration Reminders',
                  ),

                  subtitle: const Text(
                    'Save your reminder preference',
                  ),

                  value: _notificationsEnabled,

                  onChanged: (value) {
                    setState(() {
                      _notificationsEnabled = value;
                    });

                    _settingsBox.put(
                      'notificationsEnabled',
                      value,
                    );
                  },
                ),

                const Divider(height: 1),

                // Reminder days
                ListTile(
                  leading: const Icon(
                    Icons.calendar_today_outlined,
                  ),

                  title: const Text('Remind Me Before'),

                  subtitle: const Text(
                    'Days before expiration',
                  ),

                  enabled: _notificationsEnabled,

                  trailing: DropdownButton<int>(
                    value: _reminderDays,
                    underline: const SizedBox(),

                    items: const [
                      DropdownMenuItem(
                        value: 1,
                        child: Text('1 day'),
                      ),

                      DropdownMenuItem(
                        value: 3,
                        child: Text('3 days'),
                      ),

                      DropdownMenuItem(
                        value: 7,
                        child: Text('7 days'),
                      ),
                    ],

                    onChanged: _notificationsEnabled
                        ? (value) {
                            if (value == null) return;

                            setState(() {
                              _reminderDays = value;
                            });

                            _settingsBox.put(
                              'reminderDays',
                              value,
                            );
                          }
                        : null,
                  ),
                ),

                const Divider(height: 1),

                // Reminder time
                ListTile(
                  leading: const Icon(
                    Icons.access_time,
                  ),

                  title: const Text('Reminder Time'),

                  subtitle: const Text(
                    'Preferred notification time',
                  ),

                  trailing: Text(
                    _reminderTime.format(context),
                  ),

                  enabled: _notificationsEnabled,

                  onTap: _notificationsEnabled
                      ? _selectReminderTime
                      : null,
                ),
              ],
            ),
          ),

          // =========================
          // PREFERENCES
          // =========================

          _sectionTitle('PREFERENCES'),

          Card(
            child: Column(
              children: [
                // Appearance
                ListTile(
                  leading: const Icon(
                    Icons.dark_mode_outlined,
                  ),

                  title: const Text('Appearance'),

                  subtitle: const Text(
                    'Choose your app theme',
                  ),

                  trailing: DropdownButton<String>(
                    value: _appearance,
                    underline: const SizedBox(),

                    // Light mode is listed first
                    items: ['Light', 'Dark', 'System']
                        .map(
                          (theme) => DropdownMenuItem(
                            value: theme,
                            child: Text(theme),
                          ),
                        )
                        .toList(),

                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _appearance = value;
                      });

                      _settingsBox.put(
                        'appearance',
                        value,
                      );
                    },
                  ),
                ),

                const Divider(height: 1),

                // Default storage location
                ListTile(
                  leading: const Icon(
                    Icons.kitchen_outlined,
                  ),

                  title: const Text('Default Storage'),

                  subtitle: const Text(
                    'Preferred storage location',
                  ),

                  trailing: DropdownButton<String>(
                    value: _storageLocation,
                    underline: const SizedBox(),

                    items: ['Fridge', 'Freezer', 'Pantry']
                        .map(
                          (location) => DropdownMenuItem(
                            value: location,
                            child: Text(location),
                          ),
                        )
                        .toList(),

                    onChanged: (value) {
                      if (value == null) return;

                      setState(() {
                        _storageLocation = value;
                      });

                      _settingsBox.put(
                        'storageLocation',
                        value,
                      );
                    },
                  ),
                ),

                const Divider(height: 1),

                // Reset preferences
                ListTile(
                  leading: const Icon(
                    Icons.restart_alt,
                  ),

                  title: const Text(
                    'Reset Preferences',
                  ),

                  subtitle: const Text(
                    'Restore default settings',
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                  ),

                  onTap: _resetPreferences,
                ),
              ],
            ),
          ),

          // =========================
          // SUPPORT & ABOUT
          // =========================

          _sectionTitle('SUPPORT & ABOUT'),

          Card(
            child: Column(
              children: [
                // Help and FAQ
                ListTile(
                  leading: const Icon(
                    Icons.help_outline,
                  ),

                  title: const Text('Help & FAQ'),

                  subtitle: const Text(
                    'Learn how to use Fresh Guard',
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                  ),

                  onTap: _showHelp,
                ),

                const Divider(height: 1),

                // About Fresh Guard
                ListTile(
                  leading: const Icon(
                    Icons.info_outline,
                  ),

                  title: const Text(
                    'About Fresh Guard',
                  ),

                  trailing: const Icon(
                    Icons.chevron_right,
                  ),

                  onTap: _showAbout,
                ),

                const Divider(height: 1),

                // App version
                const ListTile(
                  leading: Icon(Icons.code),
                  title: Text('App Version'),
                  trailing: Text('1.0.0'),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Footer
          Center(
            child: Text(
              'Fresh Guard - Reduce Food Waste',
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme.onSurfaceVariant,
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
