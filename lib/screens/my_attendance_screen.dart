import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class MyAttendanceScreen extends StatelessWidget {
  const MyAttendanceScreen({super.key});

  Stream<Map<String, int>> _myAttendance() async* {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final snapshot = FirebaseFirestore.instance
        .collection('attendance')
        .where('studentId', isEqualTo: uid)
        .where('present', isEqualTo: true)
        .snapshots();

    await for (final data in snapshot) {
      final countPerClass = <String, int>{};
      for (final doc in data.docs) {
        final d = doc.data() as Map<String, dynamic>;
        final classId = d['classId'] ?? 'unknown';
        countPerClass[classId] = (countPerClass[classId] ?? 0) + 1;
      }
      yield countPerClass;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Attendance Summary')),
      body: StreamBuilder<Map<String, int>>(
        stream: _myAttendance(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final summary = snapshot.data!;
          if (summary.isEmpty) return const Center(child: Text('No attendance recorded yet.'));

          return ListView(
            children: summary.entries.map((entry) {
              return ListTile(
                title: Text('Class: ${entry.key}'),
                trailing: Text(
                  'Total: ${entry.value}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
