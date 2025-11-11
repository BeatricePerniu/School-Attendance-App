import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'view_classes_screen.dart';
import 'attend_class_screen.dart';
import 'my_attendance_screen.dart';

class StudentHome extends StatelessWidget {
  const StudentHome({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Student – Home'),
        actions: [
          IconButton(
            onPressed: () async {
              await auth.signOut();
              if (!context.mounted) return;
              Navigator.of(context).pushNamedAndRemoveUntil('/', (_) => false);
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.class_),
              label: const Text('View Classes'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ViewClassesScreen()));
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Attend Class'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendClassScreen()));
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              icon: const Icon(Icons.assignment),
              label: const Text('My Attendance'),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const MyAttendanceScreen()));
              },
            ),
          ],
        ),
      ),

    );
  }
}
