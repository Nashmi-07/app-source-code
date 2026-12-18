import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'profile_page.dart';

class AuthPage extends StatefulWidget {
  final bool isSignUp;
  final VoidCallback onChangeLanguage;
  const AuthPage({super.key, required this.isSignUp, required this.onChangeLanguage});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final formKey = GlobalKey<FormState>();
  final nationalIdController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final recoveryController = TextEditingController();
  late bool isSignUp;
  bool hidePassword = true, showForgotPassword = false, loading = false;
  bool get isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String tr(String en, String ar) => isArabic ? ar : en;

  @override
  void initState() { super.initState(); isSignUp = widget.isSignUp; }
  @override
  void dispose() {
    nationalIdController.dispose(); passwordController.dispose();
    confirmPasswordController.dispose(); recoveryController.dispose(); super.dispose();
  }

  Future<void> submit() async {
    if (loading || !formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => loading = true);
    try {
      final id = normalizeDigits(nationalIdController.text);
      final password = passwordController.text;
      final session = isSignUp ? await ApiService.register(id, password) : await ApiService.login(id, password);
      if (!mounted) return;
      passwordController.clear(); confirmPasswordController.clear();
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ProfilePage(session: session, onChangeLanguage: widget.onChangeLanguage)));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiError(error, isArabic))));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void switchMode() => setState(() {
    isSignUp = !isSignUp; hidePassword = true; showForgotPassword = false;
    passwordController.clear(); confirmPasswordController.clear(); recoveryController.clear();
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, actions: [TextButton.icon(onPressed: widget.onChangeLanguage, icon: const Icon(Icons.language), label: Text(isArabic ? 'English' : 'العربية'))]),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 16 : 28),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Icon(isSignUp ? Icons.person_add_alt_1_outlined : Icons.person_outline, size: 85, color: const Color(0xFF087E76)),
          const SizedBox(height: 20),
          Text(isSignUp ? tr('Create Account', 'إنشاء حساب') : tr('Welcome Back', 'أهلاً بعودتك'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Text(tr('Enter your account details', 'أدخل معلومات حسابك'), textAlign: TextAlign.center),
          const SizedBox(height: 30),
          TextFormField(controller: nationalIdController, enabled: !loading, keyboardType: TextInputType.number, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: tr('National ID', 'الرقم الوطني'), prefixIcon: const Icon(Icons.badge_outlined)), validator: (v) => RegExp(r'^[0-9]{10}$').hasMatch(normalizeDigits(v ?? '')) ? null : tr('Enter a 10-digit National ID', 'أدخل الرقم الوطني المكون من 10 أرقام')),
          const SizedBox(height: 18),
          TextFormField(controller: passwordController, enabled: !loading, obscureText: hidePassword, autocorrect: false, enableSuggestions: false, decoration: InputDecoration(labelText: tr('Password', 'كلمة المرور'), prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => hidePassword = !hidePassword), icon: Icon(hidePassword ? Icons.visibility_off : Icons.visibility))), validator: (v) {
            if (v == null || v.isEmpty) return tr('Enter your password', 'أدخل كلمة المرور');
            if (isSignUp && v.length < 8) return tr('Use at least 8 characters', 'استخدم 8 خانات على الأقل');
            if (v.length > 128) return tr('Password is too long', 'كلمة المرور طويلة جداً');
            return null;
          }),
          if (isSignUp) ...[
            const SizedBox(height: 18),
            TextFormField(controller: confirmPasswordController, enabled: !loading, obscureText: hidePassword, decoration: InputDecoration(labelText: tr('Confirm Password', 'تأكيد كلمة المرور'), prefixIcon: const Icon(Icons.lock_outline)), validator: (v) => v == passwordController.text ? null : tr('Passwords do not match', 'كلمتا المرور غير متطابقتين')),
          ],
          if (!isSignUp) ...[
            Align(alignment: AlignmentDirectional.centerEnd, child: TextButton.icon(onPressed: loading ? null : () => setState(() { showForgotPassword = !showForgotPassword; if (!showForgotPassword) recoveryController.clear(); }), icon: Icon(showForgotPassword ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down), label: Text(tr('Forgot Password?', 'نسيت كلمة المرور؟')))),
            AnimatedSize(duration: const Duration(milliseconds: 250), child: showForgotPassword ? Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: const Color(0xFFE5F1EE), borderRadius: BorderRadius.circular(12)), child: TextField(controller: recoveryController, keyboardType: TextInputType.number, textDirection: TextDirection.ltr, maxLength: 10, decoration: InputDecoration(labelText: tr('Enter your National ID', 'أدخل الرقم الوطني'), counterText: ''))) : const SizedBox.shrink()),
          ],
          const SizedBox(height: 25),
          FilledButton(onPressed: loading ? null : submit, child: loading ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2)) : Text(isSignUp ? tr('Sign Up', 'إنشاء حساب') : tr('Log In', 'تسجيل الدخول'))),
          const SizedBox(height: 15),
          TextButton(onPressed: loading ? null : switchMode, child: Text(isSignUp ? tr('Already have an account? Log In', 'لديك حساب بالفعل؟ سجل الدخول') : tr("Don't have an account? Sign Up", 'ليس لديك حساب؟ أنشئ حساباً'))),
          const SizedBox(height: 30),
          const Text('Harakeh Software', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ]))),
      ))),
    );
  }
}
