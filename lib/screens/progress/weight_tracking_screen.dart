// lib/screens/progress/weight_tracking_screen.dart - COMPLETE FIXED VERSION
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class WeightTrackingScreen extends StatefulWidget {
  @override
  _WeightTrackingScreenState createState() => _WeightTrackingScreenState();
}

class _WeightTrackingScreenState extends State<WeightTrackingScreen> {
  List<WeightEntry> _weightEntries = [];
  bool _isLoading = true;
  String _timeRange = '30'; // days

  @override
  void initState() {
    super.initState();
    _loadWeightData();
  }

  Future<void> _loadWeightData() async {
    setState(() => _isLoading = true);
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final days = int.parse(_timeRange);
        final startDate = DateTime.now().subtract(Duration(days: days));

        QuerySnapshot snapshot = await FirebaseFirestore.instance
            .collection('progress')
            .where('userId', isEqualTo: user.uid)
            .where('type', isEqualTo: 'weight')
            .orderBy('date', descending: true)
            .get();

        List<WeightEntry> entries = [];
        for (var doc in snapshot.docs) {
          try {
            final data = doc.data() as Map<String, dynamic>;
            final date = (data['date'] as Timestamp).toDate();

            if (date.isAfter(startDate)) {
              entries.add(WeightEntry(
                date: date,
                weight: (data['weight'] ?? 0).toDouble(),
              ));
            }
          } catch (e) {
            print('Error parsing weight entry: $e');
          }
        }

        entries.sort((a, b) => a.date.compareTo(b.date));

        setState(() {
          _weightEntries = entries;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading weight data: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading weight data: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Weight Tracking'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _timeRange = value);
              _loadWeightData();
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: '7', child: Text('Last 7 days')),
              PopupMenuItem(value: '30', child: Text('Last 30 days')),
              PopupMenuItem(value: '90', child: Text('Last 3 months')),
              PopupMenuItem(value: '180', child: Text('Last 6 months')),
              PopupMenuItem(value: '365', child: Text('Last year')),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: _loadWeightData,
        child: _weightEntries.isEmpty
            ? _buildEmptyState()
            : SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsCards(),
              SizedBox(height: 24),
              _buildWeightChart(),
              SizedBox(height: 24),
              _buildWeightHistory(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addWeightEntry,
        child: Icon(Icons.add),
        tooltip: 'Log Weight',
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.monitor_weight,
            size: 80,
            color: Theme.of(context).iconTheme.color?.withOpacity(0.3),
          ),
          SizedBox(height: 16),
          Text(
            'No weight data yet',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: 8),
          Text(
            'Start tracking your weight progress!',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _addWeightEntry,
            icon: Icon(Icons.add),
            label: Text('Log Weight'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    if (_weightEntries.isEmpty) return Container();

    double currentWeight = _weightEntries.last.weight;
    double startWeight = _weightEntries.first.weight;
    double change = currentWeight - startWeight;
    double changePercent = (change / startWeight) * 100;

    double minWeight = _weightEntries.map((e) => e.weight).reduce((a, b) => a < b ? a : b);
    double maxWeight = _weightEntries.map((e) => e.weight).reduce((a, b) => a > b ? a : b);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Current',
                '${currentWeight.toStringAsFixed(1)} kg',
                Icons.monitor_weight,
                Theme.of(context).primaryColor,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Change',
                '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} kg',
                change >= 0 ? Icons.trending_up : Icons.trending_down,
                change >= 0 ? Colors.red : Colors.green,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Lowest',
                '${minWeight.toStringAsFixed(1)} kg',
                Icons.arrow_downward,
                Colors.green,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Highest',
                '${maxWeight.toStringAsFixed(1)} kg',
                Icons.arrow_upward,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? color.withOpacity(0.15)
            : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? color.withOpacity(0.3)
              : color.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildWeightChart() {
    if (_weightEntries.length < 2) {
      return Card(
        child: Container(
          height: 250,
          padding: EdgeInsets.all(16),
          child: Center(
            child: Text(
              'Need at least 2 entries to show chart',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    List<FlSpot> spots = [];
    for (int i = 0; i < _weightEntries.length; i++) {
      spots.add(FlSpot(i.toDouble(), _weightEntries[i].weight));
    }

    double minY = _weightEntries.map((e) => e.weight).reduce((a, b) => a < b ? a : b) - 2;
    double maxY = _weightEntries.map((e) => e.weight).reduce((a, b) => a > b ? a : b) + 2;

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey;

    return Card(
      child: Container(
        height: 250,
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Weight Progress',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            Expanded(
              child: LineChart(
                LineChartData(
                  minY: minY,
                  maxY: maxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(0),
                            style: TextStyle(fontSize: 10, color: textColor),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value.toInt() >= _weightEntries.length) return Text('');
                          final date = _weightEntries[value.toInt()].date;
                          return Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: Text(
                              '${date.day}/${date.month}',
                              style: TextStyle(fontSize: 10, color: textColor),
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Theme.of(context).primaryColor,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightHistory() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Weight History',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  '${_weightEntries.length} entries',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            SizedBox(height: 16),
            ..._weightEntries.reversed.take(10).map((entry) {
              int index = _weightEntries.indexOf(entry);
              double? change;
              if (index > 0) {
                change = entry.weight - _weightEntries[index - 1].weight;
              }

              return Container(
                margin: EdgeInsets.only(bottom: 8),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? Theme.of(context).cardColor.withOpacity(0.5)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: isDark
                      ? Border.all(color: Colors.grey[700]!, width: 1)
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${entry.weight.toStringAsFixed(1)} kg',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          _formatDate(entry.date),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    if (change != null)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: change >= 0
                              ? Colors.red.withOpacity(isDark ? 0.2 : 0.1)
                              : Colors.green.withOpacity(isDark ? 0.2 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              change >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                              size: 16,
                              color: change >= 0 ? Colors.red : Colors.green,
                            ),
                            SizedBox(width: 4),
                            Text(
                              '${change.abs().toStringAsFixed(1)} kg',
                              style: TextStyle(
                                color: change >= 0 ? Colors.red : Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == yesterday) {
      return 'Yesterday';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Future<void> _addWeightEntry() async {
    final weightController = TextEditingController();
    final dateController = TextEditingController(
      text: DateTime.now().toString().split(' ')[0],
    );
    DateTime selectedDate = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Log Weight'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: weightController,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.monitor_weight),
                hintText: 'e.g., 70.5',
              ),
              autofocus: true,
            ),
            SizedBox(height: 16),
            TextField(
              controller: dateController,
              readOnly: true,
              decoration: InputDecoration(
                labelText: 'Date',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.calendar_today),
              ),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (date != null) {
                  selectedDate = date;
                  dateController.text = date.toString().split(' ')[0];
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final weight = double.tryParse(weightController.text);
              if (weight != null && weight > 0) {
                try {
                  User? user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    await FirebaseFirestore.instance.collection('progress').add({
                      'userId': user.uid,
                      'weight': weight,
                      'date': Timestamp.fromDate(selectedDate),
                      'type': 'weight',
                    });

                    // Update user's current weight
                    await FirebaseFirestore.instance
                        .collection('users')
                        .doc(user.uid)
                        .update({
                      'weight': weight,
                      'lastUpdated': FieldValue.serverTimestamp(),
                    });

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Weight logged successfully!')),
                    );
                    _loadWeightData();
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error logging weight: $e')),
                  );
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Please enter a valid weight')),
                );
              }
            },
            child: Text('Save'),
          ),
        ],
      ),
    );
  }
}

class WeightEntry {
  final DateTime date;
  final double weight;

  WeightEntry({required this.date, required this.weight});
}