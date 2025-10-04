import 'package:flutter/material.dart';
import '../models/expense.dart';
import 'package:intl/intl.dart';

class ExpenseList extends StatelessWidget {
  final List<Expense> expenses;
  final Function(String) onRemove;

  const ExpenseList({
    super.key,
    required this.expenses,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Color(0xFFB5B0D0)),
            SizedBox(height: 16),
            Text(
              'No expenses found',
              style: TextStyle(fontSize: 18, color: Color(0xFFB5B0D0)),
            ),
            SizedBox(height: 8),
            Text(
              'Add your first expense to get started',
              style: TextStyle(fontSize: 14, color: Color(0xFFB5B0D0)),
            ),
          ],
        ),
      );
    }

    return Container(
      color: const Color(0xFF0F0B1A), // Match the app background
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: expenses.length,
        itemBuilder: (ctx, index) {
          final expense = expenses[index];
          return Dismissible(
            key: ValueKey(expense.id),
            background: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B),
                borderRadius: BorderRadius.circular(16),
              ),
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              child: const Icon(Icons.delete, color: Colors.white, size: 30),
            ),
            direction: DismissDirection.endToStart,
            confirmDismiss: (direction) async {
              // Show confirmation dialog and wait for user response
              return await showDialog<bool>(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    backgroundColor: const Color(0xFF1A162D),
                    title: const Text(
                      'Confirm Delete',
                      style: TextStyle(color: Colors.white),
                    ),
                    content: Text(
                      'Are you sure you want to delete this ${expense.category} expense?',
                      style: const TextStyle(color: Color(0xFFB5B0D0)),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(false); // Cancel
                        },
                        child: const Text(
                          'Cancel',
                          style: TextStyle(color: Color(0xFFB5B0D0)),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).pop(true); // Confirm
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Color(0xFFFF6B6B)),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
            onDismissed: (direction) {
              // Only called if confirmDismiss returns true
              onRemove(expense.id);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF25213A),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(expense.category).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getCategoryIcon(expense.category),
                    color: _getCategoryColor(expense.category),
                  ),
                ),
                title: Text(
                  expense.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  '${expense.category} • ${DateFormat.yMd().format(expense.date)}',
                  style: const TextStyle(color: Color(0xFFB5B0D0)),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'LKR ${expense.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _formatTime(expense.date),
                      style: const TextStyle(
                        color: Color(0xFFB5B0D0),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _formatTime(DateTime date) {
    return DateFormat.jm().format(date);
  }

  Color _getCategoryColor(String category) {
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

  IconData _getCategoryIcon(String category) {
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
    return iconMap[category] ?? Icons.category;
  }
}
