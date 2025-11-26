// lib/config/mqtt_config.dart
class MqttConfig {
  static const String brokerAddress = 'da3a4cf65279448b9e7b5f08fa2f0d3c.s1.eu.hivemq.cloud';
  static const int port = 8883;   // WebSocket (non SSL)
  static const String clientId = 'flutter_monitoring_app';
  static const int keepAlivePeriod = 30;



  static const String tempTopic = '/temperature';
  static const String humidityTopic = '/humidity';
  static const String pestTopic = '/pest';
  static const String lampuTopic = '/lampu';

  static const String username = 'Phero1';
  static const String password = 'Budakonyot1';
  static const bool useSSL = true;
}
