import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'add_class_screen.dart';
import 'start_class_screen.dart';
import 'approve_enroll_screen.dart';
import 'mark_attendance_screen.dart';
import 'report_screen.dart';

class StartClassScreen extends StatefulWidget {
  const StartClassScreen({super.key});

  @override
  State<StartClassScreen> createState() => _StartClassScreenState();
}

class _StartClassScreenState extends State<StartClassScreen> {
  String? selectedClass;
  bool loading = false;
  final _db = FirebaseFirestore.instance;

  Future<void> _startSession() async {
    if (selectedClass == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please select a class first.')));
      return;
    }
    setState(() => loading = true);

    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      await _db.collection('sessions').add({
        'classId': selectedClass,
        'teacherId': uid,
        'startTime': FieldValue.serverTimestamp(),
        'status': 'active',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Class session started ✅')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Start Class')),
      body: StreamBuilder<QuerySnapshot>(
        stream: _db.collection('classes').where('teacherId', isEqualTo: uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text('No classes available.'));
          }
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  hint: const Text('Select Class'),
                  value: selectedClass,
                  items: docs.map((doc) {
                    return DropdownMenuItem<String>(
                      value: doc.id,
                      child: Text(doc['title']),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => selectedClass = val),
                ),
                const SizedBox(height: 24),
                loading
                    ? const CircularProgressIndicator()
                    : ElevatedButton.icon(
                  onPressed: _startSession,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Start Class'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
