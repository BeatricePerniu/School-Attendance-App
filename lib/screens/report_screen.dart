import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  // 🔹 Grupăm totalul prezențelor per student per clasă
  Stream<Map<String, Map<String, int>>> _attendanceSummary() async* {
    final snapshot = FirebaseFirestore.instance.collection('attendance').snapshots();

    await for (final data in snapshot) {
      final summary = <String, Map<String, int>>{}; // {classId: {studentEmail: count}}
      for (final doc in data.docs) {
        final d = doc.data() as Map<String, dynamic>;
        if (d['present'] == true) {
          final classId = d['classId'] ?? 'unknown';
          final student = d['studentEmail'] ?? 'unknown';
          summary.putIfAbsent(classId, () => {});
          summary[classId]![student] = (summary[classId]![student] ?? 0) + 1;
        }
      }
      yield summary;
    }
  }

  // 🔹 Funcție care returnează numele clasei (lookup din Firestore)
  Future<String> _getClassTitle(String classId) async {
    if (classId == 'unknown') return '(Unknown class)';
    final doc =
    await FirebaseFirestore.instance.collection('classes').doc(classId).get();
    if (doc.exists && doc.data() != null && doc.data()!['title'] != null) {
      return doc.data()!['title'] as String;
    }
    return '(Unnamed class)';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Report')),
      body: StreamBuilder<Map<String, Map<String, int>>>(
        stream: _attendanceSummary(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final summary = snapshot.data!;
          if (summary.isEmpty) {
            return const Center(child: Text('No attendance yet.'));
          }

          // 🔹 Pentru fiecare clasă, luăm numele (cu FutureBuilder)
          return ListView(
            children: summary.entries.map((classEntry) {
              final classId = classEntry.key;
              final students = classEntry.value;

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
                    elevation: 2,
                    margin: const EdgeInsets.all(8),
                    child: ExpansionTile(
                      title: Text(
                        'Class: $className',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                      children: students.entries.map((studentEntry) {
                        return ListTile(
                          title: Text(studentEntry.key),
                          trailing: Text(
                            'Total: ${studentEntry.value}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  );
                },
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
