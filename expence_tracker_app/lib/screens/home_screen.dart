import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/expense.dart';
import '../widgets/new_expense.dart';
import 'view_all_expenses_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final List<Expense> _expenses = [];
  late AnimationController _balanceAnimationController;
  late Animation<double> _balanceAnimation;
  late AnimationController _cardAnimationController;
  late Animation<double> _cardAnimation;

  @override
  void initState() {
    super.initState();
    _loadExpensesFromHive();

    // Balance animation
    _balanceAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _balanceAnimation = CurvedAnimation(
      parent: _balanceAnimationController,
      curve: Curves.easeInOut,
    );

    // Card animation
    _cardAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _cardAnimation = CurvedAnimation(
      parent: _cardAnimationController,
      curve: Curves.easeOut,
    );

    // Start animations
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _balanceAnimationController.forward();
      _cardAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _balanceAnimationController.dispose();
    _cardAnimationController.dispose();
    super.dispose();
  }

  void _loadExpensesFromHive() {
    final box = Hive.box<Expense>('expenses');
    setState(() {
      _expenses.clear();
      _expenses.addAll(box.values.cast<Expense>());
    });
  }

  void _addExpense(Expense newExpense) {
    final box = Hive.box<Expense>('expenses');
    box.put(newExpense.id, newExpense);
    setState(() {
      _expenses.add(newExpense);
    });
  }

  void _removeExpense(String id) {
    final box = Hive.box<Expense>('expenses');
    box.delete(id);
    setState(() {
      _expenses.removeWhere((expense) => expense.id == id);
    });
  }

  void _viewAllExpenses(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (ctx) => const ViewAllExpensesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalExpenses = _expenses.fold(0.0, (sum, item) => sum + item.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spend Wise'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.list_alt, size: 28),
            onPressed: () => _viewAllExpenses(context),
            tooltip: 'View All Expenses',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Balance Card with Animation
              ScaleTransition(
                scale: _cardAnimation,
                child: Container(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Balance',
                          style: TextStyle(color: Colors.white70, fontSize: 16),
                        ),
                        const SizedBox(height: 8),
                        FadeTransition(
                          opacity: _balanceAnimation,
                          child: Text(
                            'LKR ${totalExpenses.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildStatItem(
                              'Expenses',
                              _expenses.length.toString(),
                              Icons.shopping_cart,
                            ),
                            _buildStatItem(
                              'Categories',
                              _getUniqueCategories().length.toString(),
                              Icons.category,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Categories Section
              const Text(
                'Categories',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildCategorySection(),

              const SizedBox(height: 24),

              // Recent Expenses Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Expenses',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () => _viewAllExpenses(context),
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: Color(0xFF6C63FF),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Recent Expenses List
              _expenses.isEmpty
                  ? _buildEmptyState()
                  : _buildRecentExpensesList(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            backgroundColor: const Color(0xFF1A162D),
            builder:
                (ctx) => Padding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(ctx).viewInsets.bottom,
                  ),
                  child: NewExpense(onAddExpense: _addExpense),
                ),
          );
        },
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 8,
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }

  Set<String> _getUniqueCategories() {
    return _expenses.map((e) => e.category).toSet();
  }

  Widget _buildCategorySection() {
    final categoryTotals = <String, double>{};
    for (var expense in _expenses) {
      categoryTotals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }

    // Sort categories by total amount
    final sortedCategories =
        categoryTotals.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedCategories.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A162D),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(32),
        child: const Center(
          child: Text(
            'No expenses yet',
            style: TextStyle(fontSize: 16, color: Color(0xFFB5B0D0)),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A162D),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Top Categories',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            // Category Grid
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children:
                  sortedCategories.take(6).map((entry) {
                    final percentage =
                        (entry.value /
                            categoryTotals.values.reduce((a, b) => a + b)) *
                        100;
                    final color = _getCategoryColor(entry.key);

                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF25213A),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                _getCategoryIcon(entry.key),
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              entry.key,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'LKR ${entry.value.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Color(0xFFB5B0D0),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${percentage.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                color: Color(0xFF6C63FF),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(label, style: TextStyle(color: Colors.white70, fontSize: 12)),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A162D),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 16),
          const Text(
            'No expenses yet',
            style: TextStyle(fontSize: 18, color: Color(0xFFB5B0D0)),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add your first expense to get started',
            style: TextStyle(fontSize: 14, color: Color(0xFFB5B0D0)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentExpensesList() {
    // Show only the 3 most recent expenses
    final recentExpenses =
        _expenses.length > 3
            ? _expenses.sublist(_expenses.length - 3).reversed.toList()
            : _expenses.reversed.toList();

    return Column(
      children:
          recentExpenses.map((expense) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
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
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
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
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  '${expense.category} • ${_formatDate(expense.date)}',
                  style: const TextStyle(color: Color(0xFFB5B0D0)),
                ),
                trailing: Text(
                  'LKR ${expense.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF6C63FF),
                  ),
                ),
              ),
            );
          }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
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
