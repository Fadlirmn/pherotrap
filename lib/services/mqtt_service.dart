// lib/services/mqtt_service.dart
import 'dart:async';
import 'dart:typed_data';
import 'package:mqtt_client/mqtt_server_client.dart';
import '../config/mqtt_config.dart';

// ignore: depend_on_referenced_packages
import 'package:mqtt_client/mqtt_client.dart' as mqtt;

class MqttService {
  late MqttServerClient client;
  final StreamController<Map<String, double>> sensorStreamController =
  StreamController<Map<String, double>>.broadcast();
  final StreamController<bool> lampuStreamController =
  StreamController<bool>.broadcast();

  Stream<Map<String, double>> get sensorStream => sensorStreamController.stream;
  Stream<bool> get lampuStream => lampuStreamController.stream;

  Future<void> connect() async {
    client = MqttServerClient(MqttConfig.brokerAddress, '');

    // Set port
    client.port = MqttConfig.port;

    client.setProtocolV311();
    client.keepAlivePeriod = MqttConfig.keepAlivePeriod;
    client.autoReconnect = true;
    client.onConnected = _onConnected;
    client.onDisconnected = _onDisconnected;

    // Configure SSL if needed
    if (MqttConfig.useSSL) {
      client.secure = true;
      client.onBadCertificate = (dynamic certificate) => true; // For testing only
    }

    try {
      print('Connecting to MQTT Broker:');
      print('  Address: ${MqttConfig.brokerAddress}');
      print('  Port: ${MqttConfig.port}');
      print('  SSL: ${MqttConfig.useSSL}');

      if (MqttConfig.username.isNotEmpty && MqttConfig.password.isNotEmpty) {
        print('  Auth: Yes');
        await client.connect(MqttConfig.username, MqttConfig.password);
      } else {
        print('  Auth: No');
        await client.connect();
      }

      print('✅ Connected to MQTT');
      _subscribe();
      _listenToMessages();
    } catch (e) {
      print('❌ MQTT Connection Error: $e');
      client.disconnect();
      rethrow;
    }
  }

  void _onConnected() => print('MQTT: Connected');
  void _onDisconnected() => print('MQTT: Disconnected');

  void _subscribe() {
    client.subscribe(MqttConfig.tempTopic, mqtt.MqttQos.atMostOnce);
    client.subscribe(MqttConfig.humidityTopic, mqtt.MqttQos.atMostOnce);
    client.subscribe(MqttConfig.pestTopic, mqtt.MqttQos.atMostOnce);
    client.subscribe(MqttConfig.lampuTopic, mqtt.MqttQos.atMostOnce);
  }

  void _listenToMessages() {
    client.updates!.listen((c) {
      for (var msg in c) {
        final topic = msg.topic;
        try {
          final mqtt.MqttPublishMessage recMess = msg.payload as mqtt.MqttPublishMessage;
          final payload = mqtt.MqttPublishPayload.bytesToStringAsString(recMess.payload.message);

          print('Raw payload from $topic: "$payload"');

          // Handle lampu topic (boolean/string values)
          if (topic == MqttConfig.lampuTopic) {
            final lampuStatus = _parseLampuStatus(payload.trim());
            lampuStreamController.add(lampuStatus);
            print('Lampu status updated: $lampuStatus');
          }
          // Handle sensor topics (numeric values)
          else {
            final value = double.parse(payload.trim());
            sensorStreamController.add(_mapTopicToData(topic, value));
            print('Received from $topic: $value');
          }
        } catch (e) {
          print('Error parsing MQTT message from $topic: $e');
        }
      }
    });
  }

  /// Parse lampu status dari berbagai format
  bool _parseLampuStatus(String payload) {
    final lower = payload.toLowerCase();

    // Check for common "ON" values
    if (lower == '1' || lower == 'on' || lower == 'true' || lower == 'high') {
      return true;
    }

    // Check for common "OFF" values
    if (lower == '0' || lower == 'off' || lower == 'false' || lower == 'low') {
      return false;
    }

    // Default to false if unknown
    print('Unknown lampu status format: "$payload", defaulting to OFF');
    return false;
  }

  Map<String, double> _mapTopicToData(String topic, double value) {
    if (topic == MqttConfig.tempTopic) return {'temperature': value};
    if (topic == MqttConfig.humidityTopic) return {'humidity': value};
    if (topic == MqttConfig.pestTopic) return {'pest': value};
    return {};
  }

  /// Publish status lampu ke MQTT broker
  void publishLampuStatus(bool isOn) {
    try {
      if (client.connectionStatus?.state == mqtt.MqttConnectionState.connected) {
        final builder = mqtt.MqttClientPayloadBuilder();

        // Kirim "1" untuk ON, "0" untuk OFF
        builder.addString(isOn ? '1' : '0');

        client.publishMessage(
          MqttConfig.lampuTopic,
          mqtt.MqttQos.atLeastOnce,
          builder.payload!,
        );

        print('Published to ${MqttConfig.lampuTopic}: ${isOn ? "1 (ON)" : "0 (OFF)"}');
      } else {
        print('Cannot publish: MQTT not connected');
      }
    } catch (e) {
      print('Error publishing lampu status: $e');
    }
  }

  /// Publish message custom ke topic tertentu
  void publishMessage(String topic, String message) {
    try {
      if (client.connectionStatus?.state == mqtt.MqttConnectionState.connected) {
        final builder = mqtt.MqttClientPayloadBuilder();
        builder.addString(message);

        client.publishMessage(
          topic,
          mqtt.MqttQos.atLeastOnce,
          builder.payload!,
        );

        print('Published to $topic: $message');
      } else {
        print('Cannot publish: MQTT not connected');
      }
    } catch (e) {
      print('Error publishing message: $e');
    }
  }

  /// Check apakah MQTT terkoneksi
  bool get isConnected {
    return client.connectionStatus?.state == mqtt.MqttConnectionState.connected;
  }

  void disconnect() {
    try {
      client.disconnect();
    } catch (e) {
      print('Error disconnecting: $e');
    }
    sensorStreamController.close();
    lampuStreamController.close();
  }
}