// lib/services/firebase_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/sensor_data.dart';
import '../config/firebase_config.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> syncSensorData(SensorData data) async {
    try {
      await _firestore.collection(FirebaseConfig.sensorDataCollection).add({
        FirebaseConfig.temperatureField: data.temperature,
        FirebaseConfig.humidityField: data.humidity,
        FirebaseConfig.pestField: data.pest,
        FirebaseConfig.lampuStatusField: data.lampuStatus,
        FirebaseConfig.timestampField: data.timestamp,
      });
      print('Data synced to Firebase');
    } catch (e) {
      print('Firebase sync error: $e');
      rethrow;
    }
  }

  Future<List<SensorReading>> loadTemperatureHistory() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConfig.sensorDataCollection)
          .orderBy(FirebaseConfig.timestampField, descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return SensorReading(
          (data[FirebaseConfig.temperatureField] ?? 0).toDouble(),
          (data[FirebaseConfig.timestampField] as Timestamp).toDate(),
        );
      }).toList();
    } catch (e) {
      print('Error loading temperature history: $e');
      return [];
    }
  }

  Future<List<SensorReading>> loadHumidityHistory() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConfig.sensorDataCollection)
          .orderBy(FirebaseConfig.timestampField, descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return SensorReading(
          (data[FirebaseConfig.humidityField] ?? 0).toDouble(),
          (data[FirebaseConfig.timestampField] as Timestamp).toDate(),
        );
      }).toList();
    } catch (e) {
      print('Error loading humidity history: $e');
      return [];
    }
  }

  Future<List<SensorReading>> loadPestHistory() async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseConfig.sensorDataCollection)
          .orderBy(FirebaseConfig.timestampField, descending: true)
          .limit(50)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return SensorReading(
          (data[FirebaseConfig.pestField] ?? 0).toDouble(),
          (data[FirebaseConfig.timestampField] as Timestamp).toDate(),
        );
      }).toList();
    } catch (e) {
      print('Error loading pest history: $e');
      return [];
    }
  }
}