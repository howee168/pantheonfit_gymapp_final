// =============================================================================
// lib/widgets/progress_chart.dart
// =============================================================================
import 'package:flutter/material.dart';

class ProgressChart extends StatelessWidget {
@override
Widget build(BuildContext context) {
return Container(
height: 200,
padding: EdgeInsets.all(16),
decoration: BoxDecoration(
color: Theme.of(context).cardColor,
borderRadius: BorderRadius.circular(12),
boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: Offset(0, 2))],
),
child: Column(
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text('Weekly Workouts', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
Text('This Week: 5', style: TextStyle(color: Colors.grey[600])),
],
),
SizedBox(height: 16),
Expanded(
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceEvenly,
crossAxisAlignment: CrossAxisAlignment.end,
children: [
_buildBar('Mon', 0.8, context),
_buildBar('Tue', 0.6, context),
_buildBar('Wed', 1.0, context),
_buildBar('Thu', 0.4, context),
_buildBar('Fri', 0.9, context),
_buildBar('Sat', 0.7, context),
_buildBar('Sun', 0.3, context),
],
),
),
],
),
);
}

Widget _buildBar(String day, double height, BuildContext context) {
return Column(
mainAxisAlignment: MainAxisAlignment.end,
children: [
Container(
width: 20,
height: height * 100,
decoration: BoxDecoration(
color: Theme.of(context).primaryColor.withOpacity(0.8),
borderRadius: BorderRadius.circular(10),
),
),
SizedBox(height: 8),
Text(day, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
],
);
}
}
