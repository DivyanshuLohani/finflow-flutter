import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class IncomeExpenseBarChart extends StatelessWidget {
  final List<({String month, double income, double expense})> data;

  const IncomeExpenseBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text("No data yet"));
    }

    return SizedBox(
      height: 240,
      child: BarChart(
        BarChartData(
          barGroups: data.map((item) {
            return BarChartGroupData(
              x: data.indexOf(item),
              barsSpace: 6,
              barRods: [
                BarChartRodData(
                  toY: item.income,
                  color: Colors.greenAccent,
                  width: 12,
                ),
                BarChartRodData(
                  toY: item.expense,
                  color: Colors.redAccent,
                  width: 12,
                ),
              ],
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= data.length) return Container();
                  return Text(data[index].month.split('-')[1]);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
