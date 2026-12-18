import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/session_gate.dart';
import 'screens/auth_page.dart';

void main() {
  runApp(const PhysiotherapyApp());
}

class PhysiotherapyApp extends StatefulWidget {
  const PhysiotherapyApp({super.key});

  @override
  State<PhysiotherapyApp> createState() => _PhysiotherapyAppState();
}

class _PhysiotherapyAppState extends State<PhysiotherapyApp> {
  bool isArabic = false;

  void changeLanguage() {
    setState(() {
      isArabic = !isArabic;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Physiotherapy Facilities',
      debugShowCheckedModeBanner: false,

      locale: Locale(isArabic ? 'ar' : 'en'),

      supportedLocales: const [Locale('en'), Locale('ar')],

      localizationsDelegates: GlobalMaterialLocalizations.delegates,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF087E76),
        scaffoldBackgroundColor: const Color(0xFFF5FAF9),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 55)),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 55)),
        ),
      ),

      home: SessionGate(
        onChangeLanguage: changeLanguage,

        child: WelcomePage(onChangeLanguage: changeLanguage),
      ),
    );
  }
}

class WelcomePage extends StatelessWidget {
  final VoidCallback onChangeLanguage;

  const WelcomePage({super.key, required this.onChangeLanguage});

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';

    String tr(String en, String ar) {
      return isArabic ? ar : en;
    }

    void openAuthPage(bool isSignUp) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              AuthPage(isSignUp: isSignUp, onChangeLanguage: onChangeLanguage),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        actions: [
          TextButton.icon(
            onPressed: onChangeLanguage,
            icon: const Icon(Icons.language),
            label: Text(isArabic ? 'English' : 'العربية'),
          ),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.monitor_heart_outlined,
                    size: 100,
                    color: Color(0xFF087E76),
                  ),

                  const SizedBox(height: 25),

                  const Text(
                    'Physiotherapy Facilities',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    tr(
                      'Welcome to your physiotherapy platform',
                      'أهلاً بك في نظام العلاج الطبيعي',
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  FilledButton(
                    onPressed: () => openAuthPage(false),
                    child: Text(tr('Log In', 'تسجيل الدخول')),
                  ),

                  const SizedBox(height: 15),

                  OutlinedButton(
                    onPressed: () => openAuthPage(true),
                    child: Text(tr('Sign Up', 'إنشاء حساب')),
                  ),

                  const SizedBox(height: 25),

                  TextButton.icon(
                    onPressed: () => showSupportDialog(context, isArabic),
                    icon: const Icon(Icons.headset_mic_outlined),
                    label: Text(tr('Contact Support', 'تواصل مع الدعم')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),

      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                tr('Developed by', 'تم التطوير بواسطة'),
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 4),
              const Text(
                'Harakeh Software',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Shared clinic contact details, presented without leaving the welcome page.
Future<void> showSupportDialog(BuildContext context, bool isArabic) async {
  String tr(String en, String ar) => isArabic ? ar : en;
  await showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (dialogContext, animation, secondaryAnimation) => SafeArea(
      child: AlertDialog(
        icon: const Icon(Icons.headset_mic_outlined,
            color: Color(0xFF087E76), size: 42),
        title: Text(tr('Contact Support', 'تواصل مع الدعم')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Clinic contact information', 'معلومات التواصل مع العيادة')),
            const SizedBox(height: 20),
            _SupportContact(icon: Icons.email_outlined,
                label: tr('Email', 'البريد الإلكتروني'),
                value: 'info@clinicfacility.com'),
            const Divider(height: 24),
            _SupportContact(icon: Icons.phone_outlined,
                label: tr('Phone', 'الهاتف'), value: '06 5901111'),
          ],
        ),
        scrollable: true,
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(tr('Close', 'إغلاق'))),
        ],
      ),
    ),
    transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
      final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
      return FadeTransition(opacity: curved, child: ScaleTransition(
        scale: Tween<double>(begin: 0.92, end: 1).animate(curved), child: child,
      ));
    },
  );
}

class _SupportContact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SupportContact({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, color: const Color(0xFF087E76)),
      const SizedBox(width: 12),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 5),
          SelectableText(value, textDirection: TextDirection.ltr),
        ],
      )),
    ],
  );
}
