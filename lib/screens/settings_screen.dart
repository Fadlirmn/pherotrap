// lib/screens/settings_screen.dart (untuk mengubah MQTT & Firebase config)
import 'package:flutter/material.dart';
import '../config/mqtt_config.dart';
import '../config/firebase_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController brokerController;
  late TextEditingController portController;
  late TextEditingController usernameController;
  late TextEditingController passwordController;

  @override
  void initState() {
    super.initState();
    brokerController = TextEditingController(text: MqttConfig.brokerAddress);
    portController = TextEditingController(text: MqttConfig.port.toString());
    usernameController = TextEditingController(text: MqttConfig.username);
    passwordController = TextEditingController(text: MqttConfig.password);
  }

  @override
  void dispose() {
    brokerController.dispose();
    portController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'MQTT Configuration',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildTextField('Broker Address', brokerController),
          const SizedBox(height: 12),
          _buildTextField('Port', portController),
          const SizedBox(height: 12),
          _buildTextField('Username', usernameController),
          const SizedBox(height: 12),
          _buildTextField('Password', passwordController, obscure: true),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _saveSettings,
            child: const Text('Simpan Pengaturan'),
          ),
          const SizedBox(height: 24),
          const Text(
            'Firebase Configuration',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoCard('Collection', FirebaseConfig.sensorDataCollection),
          const SizedBox(height: 12),
          _buildInfoCard('Temperature Field', FirebaseConfig.temperatureField),
          const SizedBox(height: 12),
          _buildInfoCard('Humidity Field', FirebaseConfig.humidityField),
          const SizedBox(height: 12),
          _buildInfoCard('Pest Field', FirebaseConfig.pestField),
        ],
      ),
    );
  }

  Widget _buildTextField(
      String label,
      TextEditingController controller, {
        bool obscure = false,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2A3E5F)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  void _saveSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan akan diterapkan saat restart app')),
    );
  }
}