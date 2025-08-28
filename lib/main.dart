import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:institutation_payment_system/theme.dart';
import 'package:institutation_payment_system/pages/institution_registration_page.dart';
import 'package:institutation_payment_system/pages/admin_portal_page.dart';
import 'package:institutation_payment_system/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Institution Payment System',
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.system,
      routes: {
        '/': (context) => const AppHomePage(),
        '/enroll': (context) => const InstitutionRegistrationPage(),
        '/admin': (context) => const AdminPortalPage(),
      },
      initialRoute: '/',
    );
  }
}

class AppHomePage extends StatelessWidget {
  const AppHomePage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Institution Portal'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text('Choose an option to continue',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              _HomeActionCard(
                icon: Icons.apartment,
                title: 'Institution Enrollment',
                subtitle: 'Register your institution to request access',
                color: Colors.blue,
                onTap: () => Navigator.of(context).pushNamed('/enroll'),
              ),
              const SizedBox(height: 16),
              _HomeActionCard(
                icon: Icons.admin_panel_settings,
                title: 'Admin Portal',
                subtitle: 'Review and approve institution requests',
                color: Colors.green,
                onTap: () => Navigator.of(context).pushNamed('/admin'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  const _HomeActionCard(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(
                radius: 26,
                backgroundColor: color.withValues(alpha: 0.15),
                child: Icon(icon, color: color)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                  ]),
            ),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}
