// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/sensor_data.dart';
import '../services/mqtt_service.dart';
import '../services/firebase_service.dart';
import '../widgets/drawer_widget.dart';
import '../widgets/profile_sheet.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MqttService _mqttService = MqttService();
  final FirebaseService _firebaseService = FirebaseService();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  SensorData? currentData;
  bool lampuStatus = true;
  bool isMqttConnected = false;
  List<SyncLog> syncLogs = [];

  // Data untuk chart
  List<ChartDataPoint> temperatureData = [];
  List<ChartDataPoint> humidityData = [];
  List<ChartDataPoint> pestData = [];
  final int maxDataPoints = 20; // Jumlah data point maksimal yang ditampilkan

  @override
  void initState() {
    super.initState();
    _initializeMqtt();
  }

  Future<void> _initializeMqtt() async {
    try {
      await _mqttService.connect();

      setState(() {
        isMqttConnected = true;
      });

      // Listen to sensor data
      _mqttService.sensorStream.listen((data) {
        _updateSensorData(data);
      });

      // Listen to lampu status
      _mqttService.lampuStream.listen((status) {
        if (mounted) {
          setState(() {
            lampuStatus = status;
          });
          print('Lampu status changed from MQTT: $status');
        }
      });

      _addSyncLog('Terhubung ke MQTT broker', true);
    } catch (e) {
      _addSyncLog('Gagal terhubung ke MQTT - ${e.toString()}', false);
      setState(() {
        isMqttConnected = false;
      });
    }
  }

  void _updateSensorData(Map<String, double> data) {
    if (mounted) {
      final now = DateTime.now();

      setState(() {
        currentData = SensorData(
          temperature: data['temperature'] ?? currentData?.temperature ?? 0,
          humidity: data['humidity'] ?? currentData?.humidity ?? 0,
          pest: data['pest'] ?? currentData?.pest ?? 0,
          timestamp: now,
          lampuStatus: lampuStatus,
        );

        // Update chart data
        _addChartData(
          temperatureData,
          data['temperature'] ?? 0,
          now,
        );
        _addChartData(
          humidityData,
          data['humidity'] ?? 0,
          now,
        );
        _addChartData(
          pestData,
          data['pest'] ?? 0,
          now,
        );
      });

      _syncToFirebase();
    }
  }

  void _addChartData(List<ChartDataPoint> dataList, double value, DateTime timestamp) {
    dataList.add(ChartDataPoint(value: value, timestamp: timestamp));

    // Hapus data lama jika melebihi maksimal
    if (dataList.length > maxDataPoints) {
      dataList.removeAt(0);
    }
  }

  Future<void> _syncToFirebase() async {
    if (currentData != null) {
      try {
        await _firebaseService.syncSensorData(currentData!);
        _addSyncLog('Data berhasil disinkronkan', true);
      } catch (e) {
        _addSyncLog('Gagal sinkronisasi - ${e.toString()}', false);
      }
    }
  }

  void _addSyncLog(String message, bool isSuccess) {
    if (mounted) {
      setState(() {
        syncLogs.insert(
          0,
          SyncLog(
            message: message,
            isSuccess: isSuccess,
            timestamp: DateFormat('HH:mm:ss').format(DateTime.now()),
          ),
        );
        if (syncLogs.length > 10) {
          syncLogs.removeLast();
        }
      });
    }
  }

  @override
  void dispose() {
    _mqttService.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.white),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text(
          'Dashboard Monitoring',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onPressed: () => ProfileSheet.show(context),
          ),
        ],
      ),
      drawer: DrawerWidget(
        isMqttConnected: isMqttConnected,
        currentData: currentData,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(DateTime.now()),
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const SizedBox(height: 16),
              _buildConnectionStatus(),
              const SizedBox(height: 16),
              _buildLampuStatus(),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildSensorCard(
                    'Wereng',
                    '${currentData?.pest.toStringAsFixed(1) ?? '0'} ekor',
                    Icons.bug_report,
                    const Color(0xFFE74C3C),
                  ),
                  const SizedBox(width: 12),
                  _buildSensorCard(
                    'Suhu',
                    '${currentData?.temperature.toStringAsFixed(1) ?? '0'}°C',
                    Icons.thermostat,
                    const Color(0xFFE67E22),
                  ),
                  const SizedBox(width: 12),
                  _buildSensorCard(
                    'Kelembapan',
                    '${currentData?.humidity.toStringAsFixed(1) ?? '0'}%',
                    Icons.water_drop,
                    const Color(0xFF3498DB),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Chart Suhu
              _buildChart(
                title: 'Grafik Suhu',
                data: temperatureData,
                color: const Color(0xFFE67E22),
                unit: '°C',
              ),
              const SizedBox(height: 16),

              // Chart Kelembapan
              _buildChart(
                title: 'Grafik Kelembapan',
                data: humidityData,
                color: const Color(0xFF3498DB),
                unit: '%',
              ),
              const SizedBox(height: 16),

              // Chart Wereng
              _buildChart(
                title: 'Grafik Wereng',
                data: pestData,
                color: const Color(0xFFE74C3C),
                unit: 'ekor',
              ),

              const SizedBox(height: 24),
              const Text(
                'Log Sinkronisasi',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildSyncLogs(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChart({
    required String title,
    required List<ChartDataPoint> data,
    required Color color,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2A3E5F)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: data.isEmpty
                ? Center(
              child: Text(
                'Menunggu data...',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            )
                : LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  horizontalInterval: 1,
                  verticalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: const Color(0xFF2A3E5F),
                      strokeWidth: 1,
                    );
                  },
                  getDrawingVerticalLine: (value) {
                    return FlLine(
                      color: const Color(0xFF2A3E5F),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: data.length > 5 ? (data.length / 5).ceilToDouble() : 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < data.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('HH:mm').format(data[index].timestamp),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          '${value.toInt()}$unit',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border.all(
                    color: const Color(0xFF2A3E5F),
                    width: 1,
                  ),
                ),
                minX: 0,
                maxX: data.length > 1 ? (data.length - 1).toDouble() : 1,
                minY: _getMinY(data),
                maxY: _getMaxY(data),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.asMap().entries.map((entry) {
                      return FlSpot(
                        entry.key.toDouble(),
                        entry.value.value,
                      );
                    }).toList(),
                    isCurved: true,
                    color: color,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 3,
                          color: color,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withOpacity(0.1),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((spot) {
                        return LineTooltipItem(
                          '${spot.y.toStringAsFixed(1)}$unit\n${DateFormat('HH:mm').format(data[spot.x.toInt()].timestamp)}',
                          const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      }).toList();
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getMinY(List<ChartDataPoint> data) {
    if (data.isEmpty) return 0;
    final minValue = data.map((e) => e.value).reduce((a, b) => a < b ? a : b);
    return (minValue - 10).clamp(0, double.infinity);
  }

  double _getMaxY(List<ChartDataPoint> data) {
    if (data.isEmpty) return 100;
    final maxValue = data.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    return maxValue + 10;
  }

  Widget _buildConnectionStatus() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isMqttConnected
            ? const Color(0xFF1ABC9C).withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        border: Border.all(
          color: isMqttConnected
              ? const Color(0xFF1ABC9C)
              : Colors.red,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            isMqttConnected ? Icons.check_circle : Icons.error,
            color: isMqttConnected ? const Color(0xFF1ABC9C) : Colors.red,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isMqttConnected
                  ? 'Terhubung ke MQTT Broker'
                  : 'Tidak terhubung ke MQTT Broker',
              style: TextStyle(
                color: isMqttConnected ? const Color(0xFF1ABC9C) : Colors.red,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLampuStatus() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF2A3E5F)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: lampuStatus ? const Color(0xFFF39C12) : Colors.grey,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.lightbulb,
              color: Colors.white,
              size: lampuStatus ? 32 : 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status Lampu',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  lampuStatus ? 'Menyala' : 'Mati',
                  style: TextStyle(
                    color: lampuStatus ? const Color(0xFF1ABC9C) : Colors.grey,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: lampuStatus,
            onChanged: isMqttConnected ? (value) {
              _toggleLampu(value);
            } : null,
            activeColor: const Color(0xFF1ABC9C),
          ),
        ],
      ),
    );
  }

  void _toggleLampu(bool value) {
    setState(() => lampuStatus = value);

    // Publish ke MQTT
    _mqttService.publishLampuStatus(value);

    // Sync ke Firebase
    _syncToFirebase();

    // Add log
    _addSyncLog(
      'Lampu ${value ? "dinyalakan" : "dimatikan"}',
      true,
    );
  }

  Widget _buildSensorCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF2A3E5F)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncLogs() {
    if (syncLogs.isEmpty) {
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
      children: syncLogs.map((log) {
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

// Model untuk data point chart
class ChartDataPoint {
  final double value;
  final DateTime timestamp;

  ChartDataPoint({
    required this.value,
    required this.timestamp,
  });
}