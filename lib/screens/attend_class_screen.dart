import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AttendClassScreen extends StatelessWidget {
  const AttendClassScreen({super.key});

  Future<String> _getClassTitle(String classId) async {
    final doc = await FirebaseFirestore.instance.collection('classes').doc(classId).get();
    if (doc.exists && doc.data() != null && doc.data()!['title'] != null) {
      return doc.data()!['title'] as String;
    }
    return '(Unnamed class)';
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Attend Class')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('sessions')
            .where('status', isEqualTo: 'active')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final sessions = snapshot.data!.docs;

          if (sessions.isEmpty) {
            return const Center(child: Text('No active classes right now.'));
          }

          return ListView.builder(
            itemCount: sessions.length,
            itemBuilder: (context, i) {
              final s = sessions[i];
              final classId = s['classId'];

              return FutureBuilder<String>(
                future: _getClassTitle(classId),
                builder: (context, classSnap) {
                  if (!classSnap.hasData) {
                    return const ListTile(
                      title: Text('Loading class info...'),
                      trailing: CircularProgressIndicator(),
                    );
                  }
                  final className = classSnap.data!;
                  return Card(
                    child: ListTile(
                      title: Text('Class: $className'),
                      subtitle: const Text('Active session'),
                      trailing: ElevatedButton(
                        child: const Text('Join'),
                        onPressed: () {
                          FirebaseFirestore.instance.collection('attendance').add({
                            'sessionId': s.id,
                            'classId': classId,
                            'studentId': uid,
                            'studentEmail': FirebaseAuth.instance.currentUser!.email,
                            'present': true,
                            'timestamp': FieldValue.serverTimestamp(),
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('You joined "$className" ✅')),
                          );
                        },
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
