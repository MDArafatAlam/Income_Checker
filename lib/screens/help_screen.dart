import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Help & Support")),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            "FAQ",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
          const SizedBox(height: 15),
          
          _buildFAQItem("How do I delete a transaction?", "Go to the History tab and swipe the transaction item to the left."),
          _buildFAQItem("Can I reset my data?", "Yes. Go to Profile > Settings > Reset Transaction Data."),
          _buildFAQItem("Is my data saved?", "Yes, all data is saved securely in the Google Cloud (Firebase)."),
          
          const SizedBox(height: 30),
          
          const Text(
            "Contact Support",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
          const SizedBox(height: 15),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFF3F51B5),
              borderRadius: BorderRadius.circular(20),
              // FIX: withValues
              boxShadow: [BoxShadow(color: Colors.indigo.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 5))],
            ),
            child: const ListTile(
              leading: Icon(Icons.email_outlined, color: Colors.white),
              title: Text("support@pioneer.edu", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: Text("We usually reply within 24 hours.", style: TextStyle(color: Colors.white70)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        // FIX: withValues
        boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Theme(
        data: ThemeData().copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(question, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(answer, style: TextStyle(color: Colors.grey[600], height: 1.5)),
            ),
          ],
        ),
      ),
    );
  }
}