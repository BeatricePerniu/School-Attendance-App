import 'package:flutter/material.dart';
import 'add_class_screen.dart';
import 'start_class_screen.dart';
import 'approve_enroll_screen.dart';
import 'report_screen.dart';

class TeacherHome extends StatelessWidget {
  const TeacherHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Teacher – Home')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Add New Class'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AddClassScreen()));
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Class'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const StartClassScreen()));
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Confirm Enrollments'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ApproveEnrollScreen()));
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.assignment),
              label: const Text('View Reports'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen()));
              },
            ),
          ],
        ),
      ),
    );
  }
}
