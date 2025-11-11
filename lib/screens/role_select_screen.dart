import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'teacher_home.dart';
import 'student_home.dart';

class RoleSelectScreen extends StatefulWidget {
  final String email;
  final String password;
  const RoleSelectScreen({super.key, required this.email, required this.password});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  String _role = 'student'; // implicit student
  bool _loading = false;
  String? _error;

  final _auth = AuthService();

  Future<void> _finishSignUp() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final user = await _auth.signUp(widget.email, widget.password, _role);
      if (user != null) {
        // mic delay ca să se finalizeze complet login-ul
        await Future.delayed(const Duration(milliseconds: 500));

        if (_role == 'teacher') {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const TeacherHome()),
                (route) => false,
          );
        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const StudentHome()),
                (route) => false,
          );
        }
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose your role')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RadioListTile<String>(
                  title: const Text('Student'),
                  value: 'student',
                  groupValue: _role,
                  onChanged: (v) => setState(() => _role = v!),
                ),
                RadioListTile<String>(
                  title: const Text('Teacher'),
                  value: 'teacher',
                  groupValue: _role,
                  onChanged: (v) => setState(() => _role = v!),
                ),
                const SizedBox(height: 16),
                if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
                _loading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: _finishSignUp,
                  child: const Text('Create account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
