import 'package:flutter/material.dart';

class DeveloperInfoScreen extends StatelessWidget {
  const DeveloperInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // YOUR REAL TEAM DATA
    final List<Map<String, String>> developers = [
      {
        "name": "MD Arafat Alam",
        "id": "ID: 222-15-6300",
        "role": "Developer",
      },
      {
        "name": "Mominul Islam Hridoy",
        "id": "ID: 222-15-6275",
        "role": "Developer",
      },
      {
        "name": "Shahanur Islam Siam",
        "id": "ID: 222-15-6245",
        "role": "Developer",
      },
      {
        "name": "G.M. Selim Reza",
        "id": "ID: 222-15-6134",
        "role": "Developer",
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Developer Team")),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const Center(
              child: Text(
                "Meet the Creators",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF3F51B5)),
              ),
            ),
            const SizedBox(height: 5),
            Text("Pioneer Project Team", style: TextStyle(color: Colors.grey[500])),
            const SizedBox(height: 30),
            
            Expanded(
              child: ListView.builder(
                itemCount: developers.length,
                itemBuilder: (context, index) {
                  final dev = developers[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      // FIX: withValues
                      boxShadow: [BoxShadow(color: Colors.grey.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8EAF6),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.code_rounded, color: Color(0xFF3F51B5), size: 28),
                          ),
                          const SizedBox(width: 20),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dev['name']!,
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                dev['id']!,
                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w500, fontSize: 13),
                              ),
                              Text(
                                dev['role']!,
                                style: const TextStyle(color: Color(0xFF3F51B5), fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            
            Text("© 2025 Pioneer Project", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
          ],
        ),
      ),
    );
  }
}