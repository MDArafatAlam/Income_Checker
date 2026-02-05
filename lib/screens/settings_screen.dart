import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isLoading = false;

  void _showBudgetDialog(double currentBudget) {
    String initValue = currentBudget > 0 ? currentBudget.toStringAsFixed(0) : '';
    final TextEditingController budgetController = TextEditingController(text: initValue);
    
    budgetController.selection = TextSelection.fromPosition(
      TextPosition(offset: budgetController.text.length),
    );

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Text("Set Monthly Budget"),
              content: TextField(
                controller: budgetController,
                keyboardType: TextInputType.number,
                autofocus: true, 
                onChanged: (val) {
                  setState(() {});
                },
                decoration: InputDecoration(
                  hintText: "Enter amount (e.g. 5000)", 
                  // TAKA SIGN ADDED
                  prefixText: "৳ ",
                  helperText: "Enter the NEW total budget",
                  suffixIcon: budgetController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: Colors.grey),
                          onPressed: () {
                            budgetController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      double newBudget = double.tryParse(budgetController.text) ?? 0.0;
                      
                      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
                        'budget': newBudget,
                      }, SetOptions(merge: true));
                      
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          // TAKA SIGN ADDED
                          SnackBar(content: Text("Budget updated to ৳${newBudget.toStringAsFixed(0)}")),
                        );
                      }
                    }
                  },
                  child: const Text("Save"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _resetData() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Reset Data?"),
        content: const Text("This will delete ALL your transactions. This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Cancel")),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () => Navigator.pop(context, true), child: const Text("Delete All", style: TextStyle(color: Colors.white))),
        ],
      ),
    );
    if (confirm != true) return;
    
    setState(() => isLoading = true);
    
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final snapshots = await FirebaseFirestore.instance.collection('transactions').where('uid', isEqualTo: user.uid).get();
        
        for (var doc in snapshots.docs) {
          await doc.reference.delete();
        }

        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All data has been reset.")));
        }
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          double currentBudget = 0;
          if (snapshot.hasData && snapshot.data!.exists) {
            final data = snapshot.data!.data() as Map<String, dynamic>;
            currentBudget = (data['budget'] ?? 0).toDouble();
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text("Financial Goals", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
              const SizedBox(height: 10),
              
              _buildSettingTile(
                icon: Icons.savings_rounded, 
                color: Colors.green, 
                title: "Monthly Budget", 
                // TAKA SIGN ADDED
                subtitle: currentBudget > 0 ? "Current Limit: ৳${currentBudget.toStringAsFixed(0)}" : "Set a spending limit",
                onTap: () => _showBudgetDialog(currentBudget)
              ),
              
              const SizedBox(height: 25),

              const Text("App Info", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: const ListTile(
                  leading: Icon(Icons.info_outline_rounded, color: Colors.indigo),
                  title: Text("Version"),
                  trailing: Text("1.0.0", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
                ),
              ),
              
              const SizedBox(height: 25),

              const Text("Data Management", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
              const SizedBox(height: 10),
              _buildSettingTile(
                icon: Icons.delete_forever_rounded, 
                color: Colors.red, 
                title: "Reset Transaction Data", 
                subtitle: "Delete all my expenses history",
                onTap: isLoading ? () {} : _resetData,
                isLoading: isLoading
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon, 
    required Color color, 
    required String title, 
    required String subtitle, 
    required VoidCallback onTap,
    bool isLoading = false
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
        trailing: isLoading 
          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey),
      ),
    );
  }
}