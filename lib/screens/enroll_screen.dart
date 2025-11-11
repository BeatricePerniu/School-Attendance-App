import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EnrollScreen extends StatelessWidget {
  final String classId;
  final String classTitle;

  const EnrollScreen({super.key, required this.classId, required this.classTitle});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final db = FirebaseFirestore.instance;

    Future<void> enroll() async {
      try {
        final teacherDoc = await db.collection('classes').doc(classId).get();
        final teacherId = teacherDoc['teacherId'];

        await db.collection('enrollments').add({
          'classId': classId,
          'classTitle': classTitle,
          'teacherId': teacherId,
          'studentId': user.uid,
          'studentEmail': user.email,
          'status': 'pending',
          'createdAt': FieldValue.serverTimestamp(),
        });

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enrollment request sent ✅'),
        ));
        Navigator.pop(context);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Enroll in Class')),
      body: FutureBuilder<DocumentSnapshot>(
        future: db.collection('classes').doc(classId).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final classData = snapshot.data!;
          final startDate = classData['startDate'];
          final endDate = classData['endDate'];
          final recurrence = classData['recurrence'];

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.school, size: 80, color: Colors.indigo),
                  const SizedBox(height: 20),
                  Text(
                    classTitle,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text('Start: $startDate'),
                  Text('End: $endDate'),
                  Text('Recurrence: $recurrence'),
                  const SizedBox(height: 30),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.how_to_reg),
                    label: const Text('Enroll Now'),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) {
                          return AlertDialog(
                            title: const Text('Confirm Enrollment'),
                            content: Text(
                              'Do you want to enroll in "$classTitle"?\n\n'
                                  'Start: $startDate\nEnd: $endDate\nRecurrence: $recurrence',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text('Cancel'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(ctx);
                                  enroll();
                                },
                                child: const Text('Confirm Enroll'),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
