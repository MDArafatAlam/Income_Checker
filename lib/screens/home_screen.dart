import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fl_chart/fl_chart.dart'; 
import 'add_transaction_screen.dart';
import 'profile_screen.dart';
import 'history_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        body: Center(
          child: ElevatedButton(
            onPressed: () => Navigator.pushReplacement(
                context, MaterialPageRoute(builder: (_) => const LoginScreen())),
            child: const Text("Go to Login"),
          ),
        ),
      );
    }

    final List<Widget> pages = [
      DashboardView(uid: user.uid),
      const HistoryScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      appBar: _selectedIndex == 0 
        ? null 
        : AppBar(title: const Text("Pioneer"), automaticallyImplyLeading: false),
      
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AddTransactionScreen()));
              },
              backgroundColor: const Color(0xFF3F51B5),
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
      
      body: pages[_selectedIndex],
      
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10)],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          selectedItemColor: const Color(0xFF3F51B5),
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_rounded), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.pie_chart_rounded), label: "History"),
            BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Profile"),
          ],
        ),
      ),
    );
  }
}

class DashboardView extends StatelessWidget {
  final String uid;
  const DashboardView({super.key, required this.uid});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return "Good Morning";
    }
    if (hour < 17) {
      return "Good Afternoon";
    }
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('transactions')
          .where('uid', isEqualTo: uid)
          .orderBy('date', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final documents = snapshot.data?.docs ?? [];
        double totalBalance = 0;
        double totalIncome = 0;
        double totalExpense = 0;

        for (var doc in documents) {
          final data = doc.data() as Map<String, dynamic>;
          final amount = (data['amount'] ?? 0).toDouble();
          totalBalance += amount;
          if (amount > 0) {
            totalIncome += amount;
          } else {
            totalExpense += amount;
          }
        }
        
        final expenseAbs = totalExpense.abs();
        bool hasData = totalIncome > 0 || totalExpense < 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
                builder: (context, userSnap) {
                  final userData = userSnap.data?.data() as Map<String, dynamic>?;
                  final name = userData?['name'] ?? "Student";
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_getGreeting(), style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                      Text(
                        name, 
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2D3142))
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 25),

              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
                builder: (context, userSnap) {
                  if (!userSnap.hasData) return const SizedBox();
                  final userData = userSnap.data!.data() as Map<String, dynamic>?;
                  final budgetLimit = (userData?['budget'] ?? 0).toDouble();

                  if (budgetLimit <= 0) return const SizedBox();

                  double progress = (expenseAbs / budgetLimit);
                  if (progress > 1.0) progress = 1.0;
                  final isOverBudget = expenseAbs > budgetLimit;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text("Monthly Budget", style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                            // TAKA SIGN ADDED
                            Text("৳${expenseAbs.toStringAsFixed(0)} / ৳$budgetLimit", style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey[100],
                            color: isOverBudget ? Colors.redAccent : const Color(0xFF3F51B5),
                            minHeight: 8,
                          ),
                        ),
                        if (isOverBudget) ...[
                          const SizedBox(height: 5),
                          const Text("⚠️ You have exceeded your budget!", style: TextStyle(color: Colors.red, fontSize: 12)),
                        ]
                      ],
                    ),
                  );
                },
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3F51B5), Color(0xFF5C6BC0)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF3F51B5).withValues(alpha: 0.4), blurRadius: 15, offset: const Offset(0, 10)),
                  ],
                ),
                child: Row(
                  children: [
                    SizedBox(
                      height: 120,
                      width: 120,
                      child: hasData
                          ? PieChart(
                              PieChartData(
                                sectionsSpace: 0,
                                centerSpaceRadius: 25,
                                sections: [
                                  if (totalIncome > 0)
                                    PieChartSectionData(color: Colors.greenAccent, value: totalIncome, radius: 18, showTitle: false),
                                  if (totalExpense < 0)
                                    PieChartSectionData(color: Colors.redAccent, value: expenseAbs, radius: 18, showTitle: false),
                                ],
                              ),
                            )
                          : Icon(Icons.pie_chart, color: Colors.white.withValues(alpha: 0.2), size: 60),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Total Balance", style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12)),
                          const SizedBox(height: 5),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              // TAKA SIGN ADDED
                              "৳ ${totalBalance.toStringAsFixed(2)}",
                              style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  children: [
                                    const Icon(Icons.arrow_downward, color: Colors.redAccent, size: 12),
                                    const SizedBox(width: 4),
                                    // TAKA SIGN ADDED
                                    Text("৳${expenseAbs.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white, fontSize: 12)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  children: [
                                    const Icon(Icons.arrow_upward, color: Colors.greenAccent, size: 12),
                                    const SizedBox(width: 4),
                                    // TAKA SIGN ADDED
                                    Text("৳${totalIncome.toStringAsFixed(0)}", style: const TextStyle(color: Colors.white, fontSize: 12)),
                                  ],
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),
              const Text("Recent Transactions", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 15),

              documents.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Text("No transactions yet", style: TextStyle(color: Colors.grey[400])),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: documents.length > 5 ? 5 : documents.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final data = documents[index].data() as Map<String, dynamic>;
                        final amount = (data['amount'] ?? 0).toDouble();
                        final isExpense = amount < 0;

                        return Container(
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
                            title: Text(data['title'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text(data['category'] ?? 'General', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
                            trailing: Text(
                              // TAKA SIGN ADDED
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
                    ),
            ],
          ),
        );
      },
    );
  }
}