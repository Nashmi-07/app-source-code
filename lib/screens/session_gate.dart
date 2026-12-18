import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'profile_page.dart';

class SessionGate extends StatefulWidget {
  final Widget child;
  final VoidCallback onChangeLanguage;
  const SessionGate({super.key, required this.child, required this.onChangeLanguage});
  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  bool loading = true, failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) restore(); });
  }
  Future<void> restore() async {
    setState(() { loading = true; failed = false; });
    try {
      final session = await ApiService.restoreSession();
      if (!mounted) return;
      setState(() => loading = false);
      if (session != null) {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProfilePage(session: session, onChangeLanguage: widget.onChangeLanguage)));
      }
    } catch (_) {
      if (mounted) setState(() { loading = false; failed = true; });
    }
  }
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String tr(String en, String arabic) => ar ? arabic : en;
    if (!loading && !failed) return widget.child;
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.monitor_heart_outlined, size: 90, color: Color(0xFF087E76)),
      const SizedBox(height: 25),
      const Text('Physiotherapy Facilities', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
      const SizedBox(height: 30),
      if (loading) ...[
        const CircularProgressIndicator(), const SizedBox(height: 20),
        Text(tr('Checking your session...', 'جاري التحقق من جلسة الدخول...')),
      ] else ...[
        Text(tr('Connection failed. Please try again.', 'تعذر الاتصال، يرجى المحاولة مرة أخرى.'), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        FilledButton(onPressed: restore, child: Text(tr('Try Again', 'إعادة المحاولة'))),
      ],
      const SizedBox(height: 35),
      const Text('Harakeh Software', style: TextStyle(color: Colors.grey)),
    ]))))));
  }
}
