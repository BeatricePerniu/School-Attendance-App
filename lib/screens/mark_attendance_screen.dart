import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MarkAttendanceScreen extends StatelessWidget {
  final String sessionId;
  final String classId;
  const MarkAttendanceScreen({super.key, required this.sessionId, required this.classId});

  @override
  Widget build(BuildContext context) {
    final studentsRef = FirebaseFirestore.instance
        .collection('enrollments')
        .where('classId', isEqualTo: classId)
        .where('status', isEqualTo: 'approved');

    return Scaffold(
      appBar: AppBar(title: const Text('Mark Attendance')),
      body: StreamBuilder<QuerySnapshot>(
        stream: studentsRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final students = snapshot.data!.docs;
          if (students.isEmpty) return const Center(child: Text('No students enrolled.'));
          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, i) {
              final s = students[i];
              return CheckboxListTile(
                title: Text(s['studentEmail']),
                subtitle: const Text('Present'),
                value: s['present'] ?? false,
                onChanged: (val) {
                  FirebaseFirestore.instance
                      .collection('attendance')
                      .doc('${sessionId}_${s.id}')
                      .set({
                    'sessionId': sessionId,
                    'classId': classId,
                    'studentId': s['studentId'],
                    'studentEmail': s['studentEmail'],
                    'present': val,
                    'timestamp': FieldValue.serverTimestamp(),
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}
