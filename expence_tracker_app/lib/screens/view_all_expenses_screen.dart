import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart';
import '../widgets/expence_list.dart';

class ViewAllExpensesScreen extends StatefulWidget {
  const ViewAllExpensesScreen({super.key});

  @override
  State<ViewAllExpensesScreen> createState() => _ViewAllExpensesScreenState();
}

class _ViewAllExpensesScreenState extends State<ViewAllExpensesScreen> {
  final List<Expense> _expenses = [];
  final Box<Expense> _expensesBox = Hive.box<Expense>('expenses');
  late final Function() _listener;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
    // Listen to changes in the box
    _listener = _loadExpenses;
    _expensesBox.listenable().addListener(_listener);
  }

  @override
  void dispose() {
    _expensesBox.listenable().removeListener(_listener);
    super.dispose();
  }

  void _loadExpenses() {
    if (mounted) {
      setState(() {
        _expenses.clear();
        _expenses.addAll(_expensesBox.values.cast<Expense>());
      });
    }
  }

  void _removeExpense(String id) {
    _expensesBox.delete(id);
    if (mounted) {
      setState(() {
        _expenses.removeWhere((expense) => expense.id == id);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Expenses'), centerTitle: true),
      body: Container(
        decoration: const BoxDecoration(color: Color(0xFF0F0B1A)),
        child: Column(
          children: [
            // Summary Card
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF4A44B5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6C63FF).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Expenses',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'LKR ${_expenses.fold(0.0, (sum, item) => sum + item.amount).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Chip(
                      backgroundColor: Colors.white.withOpacity(0.2),
                      label: Text(
                        '${_expenses.length} items',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 12),

            // Category Summary
            Container(
              height: 120,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildCategorySummary(),
            ),

            const SizedBox(height: 16),

            // Expense List Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'All Transactions',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${_expenses.length} items',
                    style: const TextStyle(color: Color(0xFFB5B0D0)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Expense List - Removed container for free scrolling
            Expanded(
              child: ExpenseList(expenses: _expenses, onRemove: _removeExpense),
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySummary() {
    final categoryTotals = <String, double>{};
    for (var expense in _expenses) {
      categoryTotals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    final total = categoryTotals.values.fold(0.0, (a, b) => a + b);

    if (categoryTotals.isEmpty) {
      return const Center(
        child: Text(
          'No expenses yet',
          style: TextStyle(color: Color(0xFFB5B0D0)),
        ),
      );
    }

    return ListView(
      scrollDirection: Axis.horizontal,
      children:
          categoryTotals.entries.map((entry) {
            final percentage = (entry.value / total) * 100;
            final categoryData = _getCategoryData(entry.key);
            return Container(
              width: 100,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1A162D),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: categoryData['color'].withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      categoryData['icon'],
                      color: categoryData['color'],
                      size: 20,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${percentage.toStringAsFixed(0)}%',
                    style: const TextStyle(
                      color: Color(0xFF6C63FF),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    entry.key,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'LKR ${entry.value.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFFB5B0D0),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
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
      'Food': Icons.restaurant,
      'Transport': Icons.directions_car,
      'Bills': Icons.receipt,
      'Entertainment': Icons.movie,
      'Shopping': Icons.shopping_bag,
      'Health': Icons.local_hospital,
      'Education': Icons.school,
      'Other': Icons.category,
    };

    return {
      'color': colorMap[category] ?? const Color(0xFF9B9B9B),
      'icon': iconMap[category] ?? Icons.category,
    };
  }
}
