import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/expense.dart';
import '../widgets/donut_chart.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen>
    with SingleTickerProviderStateMixin {
  final List<Expense> _expenses = [];
  final Box<Expense> _expensesBox = Hive.box<Expense>('expenses');
  late final Function() _listener;
  AnimationController? _animationController;
  Animation<double>? _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
    // Listen to changes in the box
    _listener = _loadExpenses;
    _expensesBox.listenable().addListener(_listener);

    // Animation controller for fade-in effect
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController!,
      curve: Curves.easeInOut,
    );
    _animationController!.forward();
  }

  @override
  void dispose() {
    _expensesBox.listenable().removeListener(_listener);
    _animationController?.dispose();
    super.dispose();
  }

  void _loadExpenses() {
    if (mounted) {
      setState(() {
        _expenses.clear();
        _expenses.addAll(_expensesBox.values.cast<Expense>());
        _animationController?.reset();
        _animationController?.forward();
      });
    }
  }

  Map<String, double> _getCategoryTotals() {
    final categoryTotals = <String, double>{};
    for (var expense in _expenses) {
      categoryTotals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return categoryTotals;
  }

  Set<String> _getUniqueCategories() {
    return _expenses.map((e) => e.category).toSet();
  }

  Map<String, dynamic> _getCategoryData(String category) {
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

    final iconMap = {
      'Food': Icons.restaurant_rounded,
      'Transport': Icons.directions_car_rounded,
      'Bills': Icons.receipt_long_rounded,
      'Entertainment': Icons.movie_rounded,
      'Shopping': Icons.shopping_bag_rounded,
      'Health': Icons.local_hospital_rounded,
      'Education': Icons.school_rounded,
      'Other': Icons.category_rounded,
    };

    return {
      'color': colorMap[category] ?? const Color(0xFF9B9B9B),
      'icon': iconMap[category] ?? Icons.category_rounded,
    };
  }

  List<DonutChartSegment> _getDonutSegments() {
    final categoryTotals = _getCategoryTotals();
    final segments = <DonutChartSegment>[];

    // Sort categories by value in descending order
    final sortedCategories =
        categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    for (var entry in sortedCategories) {
      final categoryData = _getCategoryData(entry.key);
      segments.add(
        DonutChartSegment(
          label: entry.key,
          value: entry.value,
          color: categoryData['color'],
          icon: categoryData['icon'],
          transactionCount:
              _expenses.where((e) => e.category == entry.key).length,
        ),
      );
    }

    return segments;
  }

  @override
  Widget build(BuildContext context) {
    final categoryTotals = _getCategoryTotals();
    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);
    final donutSegments = _getDonutSegments();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0F0B1A),
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0F0B1A),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0F0B1A), Color(0xFF1A162D)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary Card with enhanced design
              Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF4A44B5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6C63FF).withOpacity(0.4),
                      blurRadius: 25,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Expenses',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'LKR ${total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildEnhancedStatItem(
                            'Expenses',
                            _expenses.length.toString(),
                            Icons.list_alt_rounded,
                            const Color(0xFFA663CC),
                          ),
                          _buildEnhancedStatItem(
                            'Categories',
                            _getUniqueCategories().length.toString(),
                            Icons.category_rounded,
                            const Color(0xFF4D96FF),
                          ),
                          _buildEnhancedStatItem(
                            'Avg. Spend',
                            _expenses.isEmpty
                                ? '0.00'
                                : (total / _expenses.length).toStringAsFixed(2),
                            Icons.trending_up_rounded,
                            const Color(0xFFFF6B6B),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Categories Donut Chart Section
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF1A162D),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'Expenses by Category',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (donutSegments.isEmpty)
                        const Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.pie_chart_outline,
                                size: 80,
                                color: Color(0xFFB5B0D0),
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No expenses yet',
                                style: TextStyle(
                                  color: Color(0xFFB5B0D0),
                                  fontSize: 18,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Add expenses to see analytics',
                                style: TextStyle(
                                  color: Color(0xFFB5B0D0),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        DonutChart(
                          segments: donutSegments,
                          size: 200,
                          strokeWidth: 20,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
