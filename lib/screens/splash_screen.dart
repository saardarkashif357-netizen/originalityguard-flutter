import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'admin_dashboard_screen.dart';
import 'teacher_dashboard_screen.dart';
import 'student_dashboard_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override State<SplashScreen> createState() => _SplashScreenState();
}
class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController c;
  @override void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..forward();
    Future.delayed(const Duration(milliseconds: 2200), next);
  }
  void next() {
    final u = context.read<AuthProvider>().currentUser;
    Widget s = const LoginScreen();
    if (u?.role == 'admin') s = const AdminDashboardScreen();
    if (u?.role == 'teacher') s = const TeacherDashboardScreen();
    if (u?.role == 'student') s = const StudentDashboardScreen();
    if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => s));
  }
  @override Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.navy,
    body: Center(child: ScaleTransition(scale: CurvedAnimation(parent: c, curve: Curves.elasticOut), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(height: 98, width: 98, decoration: BoxDecoration(color: AppTheme.primary, borderRadius: BorderRadius.circular(32)), child: const Icon(Icons.shield_rounded, color: Colors.white, size: 56)),
      const SizedBox(height: 24),
      const Text('OriginalityGuard', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      const Text('AI Academic Integrity System', style: TextStyle(color: Color(0xFFBFDBFE), fontSize: 16, fontWeight: FontWeight.w700)),
      const SizedBox(height: 28),
      const CircularProgressIndicator(color: Colors.white),
    ]))),
  );
  @override void dispose() { c.dispose(); super.dispose(); }
}
