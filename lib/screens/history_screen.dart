import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart'; 

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- CHART LOGIC ---
  List<PieChartSectionData> _getChartSections(List<QueryDocumentSnapshot> docs, bool isIncome) {
    Map<String, double> categoryTotals = {};
    double grandTotal = 0;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final amount = (data['amount'] ?? 0).toDouble();
      final category = data['category'] ?? 'Other';

      if (isIncome && amount > 0) {
        categoryTotals[category] = (categoryTotals[category] ?? 0) + amount;
        grandTotal += amount;
      } else if (!isIncome && amount < 0) {
        categoryTotals[category] = (categoryTotals[category] ?? 0) + amount.abs();
        grandTotal += amount.abs();
      }
    }

    final List<Color> colors = [
      Colors.blue, Colors.red, Colors.green, Colors.orange, Colors.purple, Colors.teal, Colors.amber
    ];
    int colorIndex = 0;

    return categoryTotals.entries.map((entry) {
      final percentage = (entry.value / grandTotal) * 100;
      final color = colors[colorIndex % colors.length];
      colorIndex++;

      return PieChartSectionData(
        color: color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(0)}%',
        radius: 45,
        titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
        badgeWidget: _Badge(entry.key, color),
        badgePositionPercentageOffset: 1.4,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Transaction History")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('transactions')
            .where('uid', isEqualTo: user?.uid)
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No transactions yet."));
          }

          final documents = snapshot.data!.docs;
          final incomeSections = _getChartSections(documents, true);
          final expenseSections = _getChartSections(documents, false);

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 20),
            itemCount: documents.length + 2,
            itemBuilder: (context, index) {
              
              // --- SECTION 1: CHARTS (Index 0) ---
              if (index == 0) {
                return Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10)],
                  ),
                  child: Column(
                    children: [
                      TabBar(
                        controller: _tabController,
                        labelColor: const Color(0xFF3F51B5),
                        unselectedLabelColor: Colors.grey,
                        indicatorColor: const Color(0xFF3F51B5),
                        indicatorSize: TabBarIndicatorSize.label,
                        tabs: const [
                          Tab(text: "Income"),
                          Tab(text: "Expense"),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 220,
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            incomeSections.isEmpty 
                              ? Center(child: Text("No Income Data", style: TextStyle(color: Colors.grey[400])))
                              : _buildPieChart(incomeSections),
                            expenseSections.isEmpty 
                              ? Center(child: Text("No Expense Data", style: TextStyle(color: Colors.grey[400])))
                              : _buildPieChart(expenseSections),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              // --- SECTION 2: TITLE (Index 1) ---
              if (index == 1) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Text(
                    "All Transactions", 
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))
                  ),
                );
              }

              // --- SECTION 3: LIST ITEMS (Index 2+) ---
              final docIndex = index - 2;
              final doc = documents[docIndex];
              final data = doc.data() as Map<String, dynamic>;
              
              final amount = (data['amount'] ?? 0).toDouble();
              final isExpense = amount < 0;
              final title = data['title'] ?? 'Unknown';
              final category = data['category'] ?? 'General';
              Timestamp t = data['date'];
              String dateText = DateFormat.yMMMd().format(t.toDate());

              // Standard Container (No Dismissible/Swipe to delete)
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))],
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isExpense ? const Color(0xFFFFEBEE) : const Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isExpense ? Icons.shopping_bag_outlined : Icons.attach_money,
                      color: isExpense ? Colors.red : Colors.green,
                      size: 20,
                    ),
                  ),
                  title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text("$dateText • $category", style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                  
                  // Simple Amount Display (No delete button)
                  trailing: Text(
                    "${isExpense ? '' : '+'}৳${amount.abs().toStringAsFixed(2)}",
                    style: TextStyle(
                      color: isExpense ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPieChart(List<PieChartSectionData> sections) {
    return PieChart(
      PieChartData(
        sections: sections,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;

  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(4),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 2)],
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}