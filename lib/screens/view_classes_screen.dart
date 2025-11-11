import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'enroll_screen.dart';

class ViewClassesScreen extends StatelessWidget {
  const ViewClassesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Classes')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('classes').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final classes = snapshot.data!.docs;
          return ListView.builder(
            itemCount: classes.length,
            itemBuilder: (context, i) {
              final c = classes[i];
              return Card(
                child: ListTile(
                  title: Text(c['title']),
                  subtitle: Text('${c['startDate']} → ${c['endDate']}'),
                  trailing: ElevatedButton(
                    child: const Text('Enroll'),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EnrollScreen(classId: c.id, classTitle: c['title'])),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
