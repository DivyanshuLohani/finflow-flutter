import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class CategoryPieChart extends StatefulWidget {
  final List<({String categoryName, double expense})> data;

  const CategoryPieChart({super.key, required this.data});

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

    if (data.isEmpty) {
      return const Center(child: Text("No expenses this month"));
    }

    final total = data.fold<double>(0, (sum, item) => sum + item.expense);

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        response == null ||
                        response.touchedSection == null) {
                      touchedIndex = null;
                      return;
                    }
                    touchedIndex = response.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              sections: List.generate(data.length, (i) {
                final item = data[i];
                final percentage = (item.expense / total) * 100;

                final isSelected = i == touchedIndex;

                return PieChartSectionData(
                  title: "${percentage.toStringAsFixed(1)}%",
                  value: item.expense,
                  color: Colors.primaries[i % Colors.primaries.length],
                  radius: isSelected ? 60 : 48,
                  titleStyle: TextStyle(
                    fontSize: isSelected ? 14 : 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                );
              }),
            ),
          ),
        ),

        const SizedBox(height: 16),

        /// Legend
        Wrap(
          spacing: 14,
          runSpacing: 10,
          children: List.generate(data.length, (i) {
            final item = data[i];
            final percent = (item.expense / total) * 100;
            final isSelected = touchedIndex == i;

            return GestureDetector(
              onTap: () => setState(() => touchedIndex = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.primaries[i % Colors.primaries.length]
                            .withOpacity(0.15)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.primaries[i % Colors.primaries.length]
                        .withOpacity(0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: Colors.primaries[i % Colors.primaries.length],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "${item.categoryName} — ${percent.toStringAsFixed(1)}%",
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}
