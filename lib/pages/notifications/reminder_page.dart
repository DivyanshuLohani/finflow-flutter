import 'package:flutter/material.dart';

import '../../widgets/notifications/reminder_tile.dart';

class RemindersPage extends StatelessWidget {
  const RemindersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final reminders = [
      {
        "title": "Food",
        "message": "You just paid your food bill",
        "time": DateTime.now(),
        "icon": Icons.fastfood,
      },
      {
        "title": "Electricity",
        "message": "Electricity bill due tomorrow",
        "time": DateTime.now().subtract(const Duration(hours: 4)),
        "icon": Icons.bolt,
      },
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        title: Text(
          "Reminders & Notifications",
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: reminders.length,
        itemBuilder: (_, i) {
          final r = reminders[i];
          return ReminderTile(
            title: r["title"] as String,
            message: r["message"] as String,
            time: r["time"] as DateTime,
            icon: r["icon"] as IconData,
            onMore: () {
              // open actions (snooze/delete/edit reminder)
            },
          );
        },
      ),
    );
  }
}
