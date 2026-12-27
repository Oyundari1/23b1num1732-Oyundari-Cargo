import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/cargo.dart';
import '../models/cargo_status.dart';

class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.history});
  final List<StatusEvent> history;

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final status in CargoStatus.values) _row(status)]);

  Widget _row(CargoStatus status) {
    final date = history
        .where((e) => e.status == status)
        .firstOrNull
        ?.createdAt;
    return ListTile(
      dense: true,
      leading: Icon(
        date == null ? Icons.radio_button_unchecked : Icons.check_circle,
      ),
      title: Text(status.label),
      trailing: Text(date == null ? '—' : formatDate(date)),
    );
  }
}
