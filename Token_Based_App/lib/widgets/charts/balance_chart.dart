import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class AssetDistributionChart extends StatelessWidget {
  final Map<String, double> assetData;

  const AssetDistributionChart({super.key, required this.assetData});

  @override
  Widget build(BuildContext context) {
    List<PieChartSectionData> sections = assetData.entries.map((entry) {
      final color =
          Colors.primaries[assetData.keys.toList().indexOf(entry.key) %
              Colors.primaries.length];
      return PieChartSectionData(
        value: entry.value,
        title: '${entry.key} (${entry.value.toStringAsFixed(1)}%)',
        color: color,
        radius: 50,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Card(
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Asset Distribution',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
