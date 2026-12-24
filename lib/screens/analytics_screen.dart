
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/expense.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  static const Color blue = Color(0xFF2563EB);

  List<Expense> expenses = [];
  bool isLoading = true;

  double totalSpending = 0;
  double monthlySpending = 0;

  Map<String, double> categoryTotals = {};

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  Future<void> loadAnalytics() async {
    final data = await DatabaseHelper.instance.getExpenses();

    final now = DateTime.now();

    double total = 0;
    double monthly = 0;
    Map<String, double> categories = {};

    for (final expense in data) {
      total += expense.amount;

      final date = DateTime.parse(expense.date);

      if (date.year == now.year && date.month == now.month) {
        monthly += expense.amount;
      }

      categories[expense.category] =
          (categories[expense.category] ?? 0) + expense.amount;
    }

    if (!mounted) return;

    setState(() {
      expenses = data;
      totalSpending = total;
      monthlySpending = monthly;
      categoryTotals = categories;
      isLoading = false;
    });
  }

  String money(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final maxAmount = sortedCategories.isEmpty
        ? 1.0
        : sortedCategories.first.value;

    final highestCategory = sortedCategories.isEmpty
        ? 'None'
        : sortedCategories.first.key;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Expense Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadAnalytics,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: loadAnalytics,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // Total Spending
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: blue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total Spending',
                    style: TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    money(totalSpending),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${expenses.length} total transactions',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Monthly Summary
            const Text(
              'Monthly Overview',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFE8F0FF),
                    child: Icon(
                      Icons.calendar_month,
                      color: blue,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text(
                      'This Month',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    money(monthlySpending),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: blue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Highest Category
            const Text(
              'Highest Spending Category',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.trending_up,
                    color: blue,
                    size: 30,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      highestCategory,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  Text(
                    sortedCategories.isEmpty
                        ? '₹0.00'
                        : money(sortedCategories.first.value),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: blue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Category Breakdown
            const Text(
              'Category-wise Spending',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            if (sortedCategories.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(25),
                  child: Text('No expense data available yet.'),
                ),
              )
            else
              ...sortedCategories.map((entry) {
                final percentage =
                (entry.value / maxAmount).clamp(0.0, 1.0);

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            entry.key,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            money(entry.value),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: blue,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: percentage,
                          minHeight: 10,
                          backgroundColor:
                          const Color(0xFFE8F0FF),
                          valueColor:
                          const AlwaysStoppedAnimation<Color>(
                            blue,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        '${(entry.value / (totalSpending == 0 ? 1 : totalSpending) * 100).toStringAsFixed(1)}% of total spending',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

