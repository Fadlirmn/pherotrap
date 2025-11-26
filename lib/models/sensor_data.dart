// lib/models/sensor_data.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class SensorData {
  final double temperature;
  final double humidity;
  final double pest;
  final DateTime timestamp;
  final bool lampuStatus;

  SensorData({
    required this.temperature,
    required this.humidity,
    required this.pest,
    required this.timestamp,
    this.lampuStatus = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'temperature': temperature,
      'humidity': humidity,
      'pest': pest,
      'timestamp': timestamp,
      'lampuStatus': lampuStatus,
    };
  }

  factory SensorData.fromMap(Map<String, dynamic> map) {
    return SensorData(
      temperature: (map['temperature'] ?? 0).toDouble(),
      humidity: (map['humidity'] ?? 0).toDouble(),
      pest: (map['pest'] ?? 0).toDouble(),
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      lampuStatus: map['lampuStatus'] ?? false,
    );
  }
}

class SensorReading {
  final double value;
  final DateTime timestamp;

  SensorReading(this.value, this.timestamp);
}

class SyncLog {
  final String message;
  final bool isSuccess;
  final String timestamp;

  SyncLog({
    required this.message,
    required this.isSuccess,
    required this.timestamp,
  });
}