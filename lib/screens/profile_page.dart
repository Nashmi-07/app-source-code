import 'notifications_page.dart';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'patient_dashboard.dart';
import 'doctor_dashboard.dart';
import 'admin_dashboard.dart';

class ProfilePage extends StatefulWidget {
  final AccountSession session;
  final VoidCallback onChangeLanguage;
  const ProfilePage({super.key, required this.session, required this.onChangeLanguage});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final formKey = GlobalKey<FormState>();
  final nationalIdController = TextEditingController();
  final experienceController = TextEditingController();
  final currentPasswordController = TextEditingController();
  final newPasswordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool showSecurity = false;
  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final birthController = TextEditingController();
  final medicalController = TextEditingController();
  String? gender;
  late bool completed, editing;
  bool loading = false, profileLoaded = false;
  String savedFirstName = '';
  String doctorFullName = ''; 
  bool get isPatient => widget.session.role == 'patient';
  bool get isArabic => Localizations.localeOf(context).languageCode == 'ar';
  String tr(String en, String ar) => isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    completed = widget.session.profileCompleted; editing = !completed;
    WidgetsBinding.instance.addPostFrameCallback((_) { if (mounted) loadProfile(); });
  }
  @override
  void dispose() {
    nationalIdController.dispose(); experienceController.dispose();
    currentPasswordController.dispose(); newPasswordController.dispose(); confirmPasswordController.dispose();
    firstNameController.dispose(); lastNameController.dispose(); phoneController.dispose(); birthController.dispose(); medicalController.dispose(); super.dispose();
  }
  void showMessage(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> loadProfile({bool openEditor = false}) async {
    if (loading) return;
    setState(() => loading = true);
    try {
      final profile = await ApiService.getProfile(widget.session.token);
      if (!mounted) return;
      nationalIdController.text = profile['national_id'] as String;
      experienceController.text = profile['experience']?.toString() ?? '';
      clearPasswords();
      firstNameController.text = profile['first_name'] ?? '';
      lastNameController.text = profile['last_name'] ?? '';
      phoneController.text = profile['phone_number'] ?? '';
      birthController.text = profile['date_of_birth'] ?? '';
      medicalController.text = profile['medical_status'] ?? '';
      setState(() {
        showSecurity = false;
        savedFirstName = firstNameController.text;
        doctorFullName = profile['full_name']?.toString() ?? '';
        gender = ['Male', 'Female'].contains(profile['gender']) ? profile['gender'] as String : null;
        completed = profile['profile_completed'] == true;
        editing = openEditor || !completed; profileLoaded = true;
      });
    } catch (error) {
      if (mounted) showMessage(apiError(error, isArabic));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> selectBirthDate() async {
    final selected = await showDatePicker(context: context, initialDate: DateTime.tryParse(birthController.text) ?? DateTime(2000, 1, 1), firstDate: DateTime(1900), lastDate: DateTime.now());
    if (selected != null && mounted) setState(() => birthController.text = selected.toIso8601String().split('T').first);
  }

  void clearPasswords() {
    currentPasswordController.clear();
    newPasswordController.clear();
    confirmPasswordController.clear();
  }

  Future<void> saveProfile() async {
    if (loading || !profileLoaded || !formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final changesCredentials = newPasswordController.text.isNotEmpty;
    if (changesCredentials) {
      final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
        title: Text(tr('Change password?', 'تغيير كلمة المرور؟')),
        content: Text(tr('You will be signed out on all devices. Sign in with your updated credentials.', 'سيتم تسجيل خروجك من جميع الأجهزة. سجل الدخول بالمعلومات الجديدة.')),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: Text(tr('Cancel', 'إلغاء'))), FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(tr('Continue', 'متابعة')))],
      ));
      if (!mounted || confirm != true) return;
    }
    if (!mounted) return;
    setState(() => loading = true);
    try {
      final result = await ApiService.request('PATCH', '/users/me/account', token: widget.session.token, data: {
        'phone_number': normalizeDigits(phoneController.text),
        'first_name': firstNameController.text.trim(),
        'last_name': lastNameController.text.trim(),
        if (isPatient) ...{
          'date_of_birth': birthController.text,
          'gender': gender,
          'medical_status': medicalController.text.trim(),
        },
        if (changesCredentials) 'current_password': currentPasswordController.text,
        if (newPasswordController.text.isNotEmpty) 'new_password': newPasswordController.text,
      });
      if (result['reauthenticate'] == true) {
        await ApiService.sessionStorage.delete(key: 'access_token');
        if (!mounted) return;
        clearPasswords();
        showMessage(tr('Password updated. Please sign in again.', 'تم تحديث كلمة المرور. يرجى تسجيل الدخول مجدداً.'));
        Navigator.of(context).popUntil((route) => route.isFirst);
        return;
      }
      if (!mounted) return;
      clearPasswords();
      setState(() {
        completed = result['profile_completed'] == true;
        editing = !completed;
        savedFirstName = firstNameController.text.trim();
        doctorFullName = '${firstNameController.text.trim()} ${lastNameController.text.trim()}'.trim();
        showSecurity = false;
      });
      showMessage(tr('Information saved successfully', 'تم حفظ المعلومات بنجاح'));
    } catch (error) {
      if (mounted) {
        showMessage(error is ApiException && error.statusCode == 403
            ? tr('Current password is incorrect or required', 'كلمة المرور الحالية غير صحيحة أو مطلوبة')
            : apiError(error, isArabic));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> deleteAccount() async {
    if (!isPatient || loading || !profileLoaded) return;
    final password = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeleteAccountDialog(),
    );
    if (!mounted || password == null || loading) return;
    setState(() => loading = true);
    try {
      await ApiService.request('POST', '/users/me/account/delete',
        token: widget.session.token,
        data: {'current_password': password, 'confirm': true},
      );
      await ApiService.sessionStorage.delete(key: 'access_token');
      if (!mounted) return;
      clearPasswords();
      showMessage(tr('Your account has been deactivated.', 'تم تعطيل حسابك.'));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) showMessage(error is ApiException && error.statusCode == 403
          ? tr('Current password is incorrect', 'كلمة المرور الحالية غير صحيحة')
          : apiError(error, isArabic));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    if (loading) return;
    setState(() => loading = true);
    try {
      await ApiService.logout(widget.session.token);
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) showMessage(apiError(error, isArabic));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String get roleName {
    switch (widget.session.role) {
      case 'doctor': return tr('Doctor', 'الطبيب');
      case 'admin': return tr('Admin', 'الإدارة');
      default: return tr('Patient', 'المريض');
    }
  }

  Widget nameField(TextEditingController controller, String label, String error, {int maxLength = 50}) => TextFormField(
    controller: controller, enabled: !loading && profileLoaded, maxLength: maxLength, textCapitalization: TextCapitalization.words,
    decoration: InputDecoration(labelText: label, prefixIcon: const Icon(Icons.person_outline), counterText: ''),
    validator: (v) => v == null || v.trim().isEmpty ? error : null,
  );

  @override
  Widget build(BuildContext context) {
    return PopScope(canPop: false, child: Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: Colors.transparent,
            leading: editing && completed
                ? IconButton(
                    tooltip: tr('Back', 'رجوع'),
                    icon: const Icon(Icons.arrow_back),
                    onPressed: loading ? null : () {
                      FocusScope.of(context).unfocus();
                      setState(() {
                        clearPasswords();
                        showSecurity = false;
                        editing = false;
                      });
                    },
                  )
                : null,
            actions: [if (!editing && completed) NotificationBell(key: ValueKey(widget.session.token), token: widget.session.token), TextButton.icon(onPressed: widget.onChangeLanguage,
              icon: const Icon(Icons.language), label: Text(isArabic ? 'English' : 'العربية'))],
          ),
        ),
      ),
      body: SafeArea(child: Center(child: SingleChildScrollView(
        padding: EdgeInsets.all(MediaQuery.sizeOf(context).width < 360 ? 16 : 24),
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 400), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.manage_accounts_outlined, size: 85, color: Color(0xFF087E76)),
          const SizedBox(height: 20),
          Text(editing ? (completed ? tr('Account Information', 'معلومات الحساب') : tr('Complete Your Profile', 'استكمال معلومات الحساب')) : tr('$roleName Dashboard', 'الواجهة الرئيسية - $roleName'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 25),
          if (!profileLoaded) ...[
            Text(tr('Loading account information', 'تحميل معلومات الحساب'), textAlign: TextAlign.center),
            if (!loading) TextButton(onPressed: () => loadProfile(), child: Text(tr('Try Again', 'إعادة المحاولة'))),
          ] else if (editing)
            Form(key: formKey, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextFormField(controller: nationalIdController, readOnly: true, enabled: !loading, keyboardType: TextInputType.number, maxLength: 10, textDirection: TextDirection.ltr,
                decoration: InputDecoration(labelText: tr('National ID', 'الرقم الوطني'), prefixIcon: const Icon(Icons.badge_outlined), suffixIcon: const Icon(Icons.lock_outline), counterText: ''),
                validator: (v) => RegExp(r'^[0-9]{10}$').hasMatch(normalizeDigits(v ?? '')) ? null : tr('Enter a 10-digit National ID', 'أدخل الرقم الوطني المكون من 10 أرقام')),
              const SizedBox(height: 18),
              nameField(firstNameController, tr('First Name *', 'الاسم الأول *'), tr('Enter your first name', 'أدخل اسمك الأول')),
              const SizedBox(height: 18),
              nameField(lastNameController, tr('Last Name *', 'اسم العائلة *'), tr('Enter your last name', 'أدخل اسم العائلة')),
              if (widget.session.role == 'doctor') ...[
                const SizedBox(height: 18),
                TextFormField(
                  controller: experienceController,
                  readOnly: true,
                  decoration: InputDecoration(labelText: tr('Experience (years)', 'سنوات الخبرة'), prefixIcon: const Icon(Icons.lock_outline), helperText: tr('Only administrators can edit experience', 'الإدارة فقط تستطيع تعديل الخبرة')),
                ),
              ],
              const SizedBox(height: 18),
              TextFormField(controller: phoneController, enabled: !loading, keyboardType: TextInputType.phone, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: tr('Phone Number *', 'رقم الهاتف *'), prefixIcon: const Icon(Icons.phone_outlined)), validator: (v) => RegExp(r'^(07[0-9]{8}|\+9627[0-9]{8})$').hasMatch(normalizeDigits(v ?? '')) ? null : tr('Enter a valid phone number', 'أدخل رقم هاتف صحيحاً')),
              if (isPatient) ...[
                const SizedBox(height: 18),
                TextFormField(controller: birthController, readOnly: true, enabled: !loading, onTap: selectBirthDate, decoration: InputDecoration(labelText: tr('Date of Birth *', 'تاريخ الميلاد *'), prefixIcon: const Icon(Icons.calendar_month_outlined)), validator: (v) => v == null || v.isEmpty ? tr('Select your date of birth', 'اختر تاريخ ميلادك') : null),
                const SizedBox(height: 18),
                DropdownButtonFormField<String>(key: ValueKey(gender), initialValue: gender, isExpanded: true, decoration: InputDecoration(labelText: tr('Gender *', 'الجنس *'), prefixIcon: const Icon(Icons.people_outline)), items: [
                  DropdownMenuItem(value: 'Male', child: Text(tr('Male', 'ذكر'))),
                  DropdownMenuItem(value: 'Female', child: Text(tr('Female', 'أنثى'))),
                ], onChanged: loading ? null : (v) => setState(() => gender = v), validator: (v) => v == null ? tr('Select your gender', 'اختر الجنس') : null),
                const SizedBox(height: 18),
                TextFormField(controller: medicalController, enabled: !loading, maxLines: 4, maxLength: 2000, decoration: InputDecoration(labelText: tr('Medical Condition (Optional)', 'وصف الحالة الصحية (اختياري)'), alignLabelWithHint: true, prefixIcon: const Icon(Icons.medical_information))),
              ],
              if (completed) ...[
                const SizedBox(height: 20),
                OutlinedButton.icon(onPressed: loading ? null : () => setState(() {
                  showSecurity = !showSecurity;
                  if (!showSecurity) clearPasswords();
                }), icon: const Icon(Icons.lock_outline), label: Text(tr('Change Password', 'تغيير كلمة المرور'))),
                if (showSecurity) ...[
                  const SizedBox(height: 12),
                  Text(tr('Enter your current password and choose a new password.', 'أدخل كلمة المرور الحالية واختر كلمة مرور جديدة.')),
                  const SizedBox(height: 18),
                  TextFormField(controller: currentPasswordController, enabled: !loading, obscureText: true, autocorrect: false, enableSuggestions: false, decoration: InputDecoration(labelText: tr('Current Password', 'كلمة المرور الحالية')),
                    validator: (v) => newPasswordController.text.isNotEmpty && (v == null || v.isEmpty) ? tr('Enter your current password', 'أدخل كلمة المرور الحالية') : null),
                  const SizedBox(height: 18),
                  TextFormField(controller: newPasswordController, enabled: !loading, obscureText: true, autocorrect: false, enableSuggestions: false, decoration: InputDecoration(labelText: tr('New Password (optional)', 'كلمة المرور الجديدة (اختياري)')),
                    validator: (v) => v != null && v.isNotEmpty && (v.length < 8 || v.length > 128) ? tr('Use 8–128 characters', 'استخدم 8–128 خانة') : null),
                  const SizedBox(height: 18),
                  TextFormField(controller: confirmPasswordController, enabled: !loading, obscureText: true, autocorrect: false, enableSuggestions: false, decoration: InputDecoration(labelText: tr('Confirm New Password', 'تأكيد كلمة المرور الجديدة')),
                    validator: (v) => (v ?? '') != newPasswordController.text ? tr('Passwords do not match', 'كلمتا المرور غير متطابقتين') : null),
                ],
              ],
              const SizedBox(height: 25),
              FilledButton(onPressed: loading ? null : saveProfile, child: Text(tr('Save Information', 'حفظ المعلومات'))),
            ]))
          else if (isPatient)
            PatientDashboard(firstName: savedFirstName, token: widget.session.token, onProfile: loading ? null : () => loadProfile(openEditor: true))
          else if (widget.session.role == 'doctor')
            DoctorDashboard(fullName: doctorFullName, token: widget.session.token, onProfile: loading ? null : () => loadProfile(openEditor: true))
          else if (widget.session.role == 'admin')
            AdminDashboard(fullName: doctorFullName, token: widget.session.token, onProfile: loading ? null : () => loadProfile(openEditor: true))
          else ...[
            Text(tr('Welcome!', 'أهلاً بك!'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 25),
            OutlinedButton.icon(onPressed: loading ? null : () => loadProfile(openEditor: true), icon: const Icon(Icons.person_outline), label: Text(tr('Account Information', 'معلومات الحساب'))),
          ],
          if (isPatient && profileLoaded && editing) ...[
            const SizedBox(height: 24),
            const Divider(),
            OutlinedButton.icon(
              onPressed: loading ? null : deleteAccount,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red.shade800),
              icon: const Icon(Icons.delete_outline),
              label: Text(tr('Deactivate Account', 'تعطيل الحساب')),
            ),
          ],
          if (loading) ...[const SizedBox(height: 20), const Center(child: CircularProgressIndicator())],
          const SizedBox(height: 20),
          OutlinedButton.icon(onPressed: loading ? null : logout, icon: const Icon(Icons.logout), label: Text(tr('Log Out', 'تسجيل الخروج'))),
          const SizedBox(height: 35),
          const Text('Harakeh Software', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ])),
      ))),
    ));
  }
}


class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();
  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final password = TextEditingController();
  final keyForm = GlobalKey<FormState>();
  @override
  void dispose() {
    password.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    String tr(String en, String arabic) => ar ? arabic : en;
    return AlertDialog(
      title: Text(tr('Deactivate your account?', 'تعطيل حسابك؟')),
      content: SingleChildScrollView(child: Form(key: keyForm, child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('Your login access will be disabled and active appointments cancelled. Medical reports and historical records are retained. Download any reports you need before continuing.',
              'سيتم تعطيل دخولك وإلغاء المواعيد الفعالة مع الاحتفاظ بالتقارير الطبية والسجلات السابقة. نزّل التقارير التي تحتاجها قبل المتابعة.')),
          const SizedBox(height: 16),
          TextFormField(
            controller: password,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 128,
            decoration: InputDecoration(labelText: tr('Current Password', 'كلمة المرور الحالية'), counterText: ''),
            validator: (v) => v == null || v.isEmpty ? tr('Enter your password', 'أدخل كلمة المرور') : null,
          ),
        ],
      ))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('Cancel', 'إلغاء'))),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red.shade800, foregroundColor: Colors.white),
          onPressed: () {
            if (keyForm.currentState!.validate()) Navigator.pop(context, password.text);
          },
          child: Text(tr('Deactivate Account', 'تعطيل الحساب')),
        ),
      ],
    );
  }
}
