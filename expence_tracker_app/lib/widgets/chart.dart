import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';
import 'package:expence_tracker_app/extensions/list_extension.dart';

class Chart extends StatelessWidget {
  final List<Expense> expenses;

  const Chart({super.key, required this.expenses});

  List<double> _getWeeklyTotals() {
    final weekTotals = List<double>.filled(7, 0);
    for (var expense in expenses) {
      final day = expense.date.weekday % 7; // Sunday = 0
      weekTotals[day] += expense.amount;
    }
    return weekTotals;
  }

  Map<String, double> _getCategoryTotals() {
    final categoryTotals = <String, double>{};
    for (var expense in expenses) {
      categoryTotals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return categoryTotals;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weeklyTotals = _getWeeklyTotals();
    final categoryTotals = _getCategoryTotals();
    final maxY = weeklyTotals.reduce((a, b) => a > b ? a : b) * 1.1;

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A162D),
        borderRadius: BorderRadius.circular(24),
      ),
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFF25213A),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: TabBar(
                labelColor: const Color(0xFF6C63FF),
                unselectedLabelColor: const Color(0xFFB5B0D0),
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: const Color(0xFF6C63FF).withOpacity(0.2),
                ),
                // Fixed size for tabs
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                tabs: const [
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.show_chart_rounded, size: 16),
                        SizedBox(width: 4),
                        Text('Weekly', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.pie_chart_rounded, size: 16),
                        SizedBox(width: 4),
                        Text('Categories', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 300,
              child: TabBarView(
                children: [
                  // Enhanced Line Chart
                  _buildWeeklyLineChart(weeklyTotals, maxY),

                  // Enhanced Category Chart
                  _buildCategoryChart(categoryTotals),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyLineChart(List<double> weeklyTotals, double maxY) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Chart Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'This Week',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Total: LKR ${weeklyTotals.reduce((a, b) => a + b).toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xFFB5B0D0), fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Line Chart
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine:
                      (value) => FlLine(
                        color: const Color(0xFF25213A),
                        strokeWidth: 1,
                      ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final days = [
                          'Sun',
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                        ];
                        return SideTitleWidget(
                          meta: meta,
                          space: 8,
                          child: Text(
                            days[value.toInt()],
                            style: const TextStyle(
                              color: Color(0xFFB5B0D0),
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize:
                          70, // Increased from 50 to 70 for better display of larger amounts
                      getTitlesWidget: (value, meta) {
                        // Format the value to show in thousands or millions if large
                        String formattedValue;
                        if (value >= 1000000) {
                          formattedValue =
                              'LKR${(value / 1000000).toStringAsFixed(1)}M';
                        } else if (value >= 1000) {
                          formattedValue =
                              'LKR${(value / 1000).toStringAsFixed(1)}K';
                        } else {
                          formattedValue = 'LKR${value.toInt()}';
                        }

                        return Text(
                          formattedValue,
                          style: const TextStyle(
                            color: Color(0xFFB5B0D0),
                            fontWeight: FontWeight.w500,
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFF25213A),
                      width: 1,
                    ),
                    left: BorderSide(color: const Color(0xFF25213A), width: 1),
                  ),
                ),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: maxY == 0 ? 10 : maxY,
                lineBarsData: [
                  LineChartBarData(
                    spots:
                        weeklyTotals.asMap().entries.map((entry) {
                          return FlSpot(entry.key.toDouble(), entry.value);
                        }).toList(),
                    isCurved: true,
                    color: const Color(0xFF6C63FF),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 6,
                          color: const Color(0xFF4A44B5),
                          strokeWidth: 2,
                          strokeColor: const Color(0xFF6C63FF),
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF6C63FF).withOpacity(0.2),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((touchedSpot) {
                        final day =
                            [
                              'Sun',
                              'Mon',
                              'Tue',
                              'Wed',
                              'Thu',
                              'Fri',
                              'Sat',
                            ][touchedSpot.x.toInt()];
                        return LineTooltipItem(
                          '$day\nLKR ${touchedSpot.y.toStringAsFixed(2)}',
                          const TextStyle(
                            color: Colors.white,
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

  Widget _buildCategoryChart(Map<String, double> categoryTotals) {
    if (categoryTotals.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Color(0xFFB5B0D0)),
        ),
      );
    }

    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);

    // Sort categories by value in descending order
    final sortedCategories =
        categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Chart Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'By Category',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Total: LKR ${total.toStringAsFixed(2)}',
                style: const TextStyle(color: Color(0xFFB5B0D0), fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Detailed Pie Chart Only
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 50,
                    startDegreeOffset: -90,
                    sections:
                        sortedCategories.map((entry) {
                          final color = _getColorForCategory(entry.key);
                          final percentage = (entry.value / total * 100);

                          return PieChartSectionData(
                            color: color,
                            value: entry.value,
                            title:
                                percentage > 10
                                    ? '${percentage.toStringAsFixed(1)}%'
                                    : '',
                            radius: 20,
                            titleStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color:
                                  color.computeLuminance() > 0.5
                                      ? Colors.black
                                      : Colors.white,
                            ),
                          );
                        }).toList(),
                  ),
                ),
                // Center display with total
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF25213A),
                    border: Border.all(
                      color: const Color(0xFF6C63FF).withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            color: Color(0xFFB5B0D0),
                            fontSize: 10,
                          ),
                        ),
                        Text(
                          'LKR',
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 9,
                          ),
                        ),
                        Text(
                          '${total.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C63FF),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Category List Below Chart
          const SizedBox(height: 16),
          Container(
            height: 80,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children:
                  sortedCategories.map((entry) {
                    final color = _getColorForCategory(entry.key);
                    final percentage = (entry.value / total * 100);

                    return Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF25213A),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            entry.key,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'LKR ${entry.value.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFFB5B0D0),
                              fontSize: 9,
                            ),
                          ),
                          Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Color(0xFF6C63FF),
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForIndex(int index) {
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFF4D96FF),
      const Color(0xFFFF6B6B),
      const Color(0xFFFFD166),
      const Color(0xFF6A994E),
      const Color(0xFFA663CC),
      const Color(0xFFF15BB5),
    ];
    return colors[index % colors.length];
  }

  Color _getColorForCategory(String category) {
    final colorMap = {
      'Food': const Color(0xFFFF6B6B),
      'Transport': const Color(0xFF4D96FF),
      'Bills': const Color(0xFFFFD166),
      'Entertainment': const Color(0xFF6A994E),
      'Shopping': const Color(0xFFA663CC),
      'Health': const Color(0xFF2A9D8F),
      'Education': const Color(0xFFF15BB5),
      'Other': const Color(0xFF9B9B9B),
    };
    return colorMap[category] ?? const Color(0xFF9B9B9B);
  }
}
