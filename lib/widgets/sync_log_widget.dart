// lib/widgets/sync_log_widget.dart
import 'package:flutter/material.dart';
import '../models/sensor_data.dart';

class SyncLogWidget extends StatelessWidget {
  final List<SyncLog> logs;

  const SyncLogWidget({Key? key, required this.logs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (logs.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2A3E5F)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text(
            'Belum ada log sinkronisasi',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ),
      );
    }

    return Column(
      children: logs.map((log) {
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF2A3E5F)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(
                log.isSuccess ? Icons.check_circle : Icons.cancel,
                color: log.isSuccess ? const Color(0xFF1ABC9C) : Colors.red,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  log.message,
                  style: TextStyle(
                    color: log.isSuccess ? Colors.grey : Colors.red[300],
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                log.timestamp,
                style: const TextStyle(color: Colors.grey, fontSize: 10),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
