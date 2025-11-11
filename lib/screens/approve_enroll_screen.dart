import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'approve_enroll_screen.dart';

class ApproveEnrollScreen extends StatelessWidget {
  const ApproveEnrollScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Student Enrollment')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('enrollments')
            .where('teacherId', isEqualTo: uid)
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final enrollments = snapshot.data!.docs;
          if (enrollments.isEmpty) {
            return const Center(child: Text('No pending enrollments'));
          }
          return ListView.builder(
            itemCount: enrollments.length,
            itemBuilder: (context, index) {
              final e = enrollments[index];
              return ListTile(
                title: Text(e['studentEmail']),
                subtitle: Text('Class: ${e['classTitle']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check, color: Colors.green),
                      onPressed: () {
                        FirebaseFirestore.instance
                            .collection('enrollments')
                            .doc(e.id)
                            .update({'status': 'approved'});
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.red),
                      onPressed: () {
                        FirebaseFirestore.instance
                            .collection('enrollments')
                            .doc(e.id)
                            .update({'status': 'rejected'});
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
