import 'package:flutter/material.dart';
import '../services/admin_api.dart';
import '../services/api_service.dart';
import 'patient_page_ui.dart';
import 'conversation_page.dart';

String value(Map<String,dynamic> row, String key) => row[key]?.toString() ?? '';

class AdminListPage extends StatefulWidget {
  final AdminApi api;
  final String section;
  const AdminListPage({super.key, required this.api, required this.section});
  @override
  State<AdminListPage> createState() => _AdminListPageState();
}

class _AdminListPageState extends State<AdminListPage> {
  late Future<List<Map<String,dynamic>>> future;
  String search = '', status = 'All';
  bool rejecting = false;
  bool changingRestriction = false;
  String tr(String en, String ar) => patientTr(context, en, ar);
  bool get ar => Localizations.localeOf(context).languageCode == 'ar';
  @override
  void initState() { super.initState(); future = widget.api.list(widget.section); }
  void refresh() => setState(() => future = widget.api.list(widget.section));
  String get title => switch (widget.section) {
    'doctors' => tr('Manage Doctors','إدارة الأطباء'),
    'patients' => tr('Manage Patients','إدارة المرضى'),
    'bookings' => tr('All Appointments','جميع المواعيد'),
    _ => tr('Chat Monitoring','مراقبة المحادثات'),
  };
  Future<void> edit([Map<String,dynamic>? row]) async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(builder: (_) => DoctorEditor(api: widget.api, doctor: row)));
    if (mounted && saved == true) refresh();
  }
  Future<void> addPatient() async {
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => PatientEditor(api: widget.api),
    ));
    if (mounted && saved == true) refresh();
  }
  Future<void> deleteAccount(Map<String,dynamic> row, String name) async {
    final doctor = widget.section == 'doctors';
    final deleted = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdminDeleteDialog(api: widget.api, doctor: doctor,
        accountId: row[doctor ? 'doctor_id' : 'patient_id'] as int, name: name),
    );
    if (mounted && deleted == true) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Account deactivated','تم تعطيل الحساب'))));
      refresh();
    }
  }
  Future<void> rejectAppointment(Map<String,dynamic> row) async {
    if (rejecting) return;
    final ok = await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      title:Text(tr('Reject appointment?','رفض الموعد؟')),
      content:Text(tr('The appointment will be rejected and its time released.','سيتم رفض الموعد وإتاحة الوقت للحجز مجدداً.')),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text(tr('Back','رجوع'))),
        FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(tr('Reject appointment','رفض الموعد')))],
    ));
    if (!mounted || ok != true || rejecting) return;
    setState(()=>rejecting=true);
    try {
      await widget.api.request('POST','/bookings/${row['booking_id']}/reject',data:{
        'booking_date':row['booking_date'], 'booking_time':row['booking_time'],
        'visit_address':row['visit_address'], 'status':row['status'],
      });
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('Appointment rejected','تم رفض الموعد'))));
    } catch(e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(
        e is ApiException && e.statusCode==409
          ? tr('Appointment changed or cannot be rejected. Refresh and try again.','تغير الموعد أو لا يمكن رفضه. حدّث البيانات وحاول مجدداً.')
          : adminError(e,ar),
      )));
    } finally {
      if(mounted) {setState(()=>rejecting=false);refresh();}
    }
  }
  Future<void> changeRestriction(Map<String,dynamic> row, String action) async {
    if (changingRestriction) return;
    final block = action == 'block';
    final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(
      title: Text(block ? tr('Block booking for one year?', 'حظر الحجز لمدة سنة؟') : tr('Unblock and reset warnings?', 'رفع الحظر وتصفير الإنذارات؟')),
      content: Text(block ? tr('The patient cannot make new bookings or reschedule. Existing appointments and medical reports are preserved.', 'لن يستطيع المريض إنشاء حجز أو تعديله. تبقى المواعيد والتقارير الحالية محفوظة.') : tr('The patient can book again. Historical warnings are kept in the booking history.', 'يمكن للمريض الحجز مجدداً. تبقى الإنذارات السابقة في سجل الحجوزات.')),
      actions: [TextButton(onPressed: () => Navigator.pop(c,false), child: Text(tr('Cancel','إلغاء'))), FilledButton(onPressed: () => Navigator.pop(c,true), child: Text(tr('Confirm','تأكيد')))],
    ));
    if (!mounted || ok != true || changingRestriction) return;
    setState(() => changingRestriction = true);
    try {
      await widget.api.request('PATCH', '/patients/${row['patient_id']}/booking-restriction', data: {'action': action});
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Booking restriction updated','تم تحديث قيود الحجز'))));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(adminError(e,ar))));
    } finally {
      if (mounted) { setState(() => changingRestriction = false); refresh(); }
    }
  }
  Widget item(Map<String,dynamic> row) {
    final isDoctor = widget.section == 'doctors';
    final isPatient = widget.section == 'patients';
    final chat = widget.section == 'conversations';
    final name = isDoctor ? value(row,'full_name') : isPatient ? '${value(row,'first_name')} ${value(row,'last_name')}'.trim() : value(row,'patient_name');
    return Card(color: Colors.white, margin: const EdgeInsets.only(bottom:12), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(name.isEmpty ? tr('Name not entered','الاسم غير مدخل') : name, style: const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
      const SizedBox(height:8),
      if (isDoctor || isPatient) ...[
        Text('${tr('ID','الرقم')}: ${row[isDoctor?'doctor_id':'patient_id']}'),
        Text('${tr('National ID','الرقم الوطني')}: ${value(row,'national_id')}'),
        if (isDoctor) Text('${tr('Experience (years)', 'سنوات الخبرة')}: ${row['experience'] ?? tr('Not specified', 'غير محددة')}'),
        Text('${tr('Phone','الهاتف')}: ${value(row,'phone_number')}'),
        if (isPatient) ...[
          const SizedBox(height:10),
          Text('${tr('Warnings','الإنذارات')}: ${row['rejection_count'] ?? 0} / 5'),
          if (bookingIsBlocked(row))
            Text('${tr('Blocked until','محظور حتى')}: ${row['blocked_until'] == null ? tr('Date pending repair','التاريخ بحاجة إلى إصلاح') : bookingBlockDate(context,row['blocked_until'])}', style: TextStyle(color: Theme.of(context).colorScheme.error)),
          OutlinedButton.icon(onPressed: changingRestriction || bookingIsBlocked(row) ? null : () => changeRestriction(row,'block'), icon: const Icon(Icons.block), label: Text(tr('Block booking for one year','حظر الحجز سنة'))),
          OutlinedButton.icon(onPressed: changingRestriction || (!bookingIsBlocked(row) && bookingWarningCount(row) == 0) ? null : () => changeRestriction(row,'reset'), icon: const Icon(Icons.lock_open), label: Text(tr('Unblock / reset warnings','رفع الحظر / تصفير الإنذارات'))),
        ],
        if (isDoctor) ...[const SizedBox(height:10), OutlinedButton.icon(onPressed: () => edit(row), icon: const Icon(Icons.edit_outlined), label: Text(tr('Edit doctor','تعديل الطبيب')))],
        const SizedBox(height:10),
        OutlinedButton.icon(
          onPressed: () => deleteAccount(row,name),
          style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          icon: const Icon(Icons.delete_outline),
          label: Text(isDoctor ? tr('Deactivate Doctor','تعطيل الطبيب') : tr('Deactivate Patient','تعطيل المريض')),
        ),
      ] else ...[
        Text('${tr('Booking','الحجز')} #${row['booking_id']}'),
        Text('${tr('Doctor','الطبيب')}: ${value(row,'doctor_name')}'),
        Text('${value(row,'booking_date')} · ${value(row,'booking_time')}'),
        Text(bookingStatus(context,value(row,'status'))),
        if (!chat) Text('${tr('Address','العنوان')}: ${value(row,'visit_address')}'),
        if (!chat && row['can_reject']==true) ...[
          const SizedBox(height:10),
          OutlinedButton.icon(onPressed:rejecting?null:()=>rejectAppointment(row),
            style:OutlinedButton.styleFrom(foregroundColor:Theme.of(context).colorScheme.error),
            icon:const Icon(Icons.event_busy),label:Text(tr('Reject appointment','رفض الموعد'))),
        ],
        if (chat) ...[const SizedBox(height:10), OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AdminConversationPage(api:widget.api,booking:row))), icon: const Icon(Icons.forum_outlined), label: Text(tr('Review conversation','مراجعة المحادثة')))],
      ],
    ])));
  }
  @override
  Widget build(BuildContext context) => PatientPage(title:title, child: Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    if (widget.section == 'doctors') ...[FilledButton.icon(onPressed: () => edit(),icon:const Icon(Icons.person_add_alt_1),label:Text(tr('Add Doctor','إضافة طبيب'))),const SizedBox(height:12)],
    if (widget.section == 'patients') ...[FilledButton.icon(onPressed: addPatient,icon:const Icon(Icons.person_add_alt_1),label:Text(tr('Add Patient','إضافة مريض'))),const SizedBox(height:12)],
    if (widget.section == 'conversations') ...[Text(tr('Confidential. Access is recorded. Review only for authorized clinic purposes.','محتوى سري. يتم تسجيل الوصول. المراجعة لأغراض العيادة المصرح بها فقط.')),const SizedBox(height:12)],
    TextField(onChanged:(v)=>setState(()=>search=v.trim().toLowerCase()),decoration:InputDecoration(labelText:tr('Search','بحث'),prefixIcon:const Icon(Icons.search))),
    const SizedBox(height:12),
    if (widget.section == 'bookings') ...[
      DropdownButtonFormField<String>(initialValue:status,isExpanded:true,decoration:InputDecoration(labelText:tr('Status','الحالة')),items:['All','Pending','Confirmed','Completed','Cancelled','Rejected'].map((s)=>DropdownMenuItem(value:s,child:Text(s=='All'?tr('All','الكل'):bookingStatus(context,s)))).toList(),onChanged:(v){if(v!=null)setState(()=>status=v);}),const SizedBox(height:12),
    ],
    OutlinedButton.icon(onPressed:refresh,icon:const Icon(Icons.refresh),label:Text(tr('Refresh','تحديث'))),const SizedBox(height:16),
    FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(context,snap){
      if(snap.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
      if(snap.hasError)return PatientLoadError(message:adminError(snap.error!,ar),retry:refresh);
      final rows=snap.data!.where((r)=>(status=='All'||r['status']==status)&&r.values.any((v)=>v.toString().toLowerCase().contains(search))).toList();
      if(rows.isEmpty)return PatientNotice(icon:Icons.inbox_outlined,title:tr('No results','لا توجد نتائج'),description:tr('No matching records.','لا توجد سجلات مطابقة.'));
      return Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:rows.map(item).toList());
    }),
  ]));
}

class DoctorEditor extends StatefulWidget {
  final AdminApi api;
  final Map<String,dynamic>? doctor;
  const DoctorEditor({super.key,required this.api,this.doctor});
  @override
  State<DoctorEditor> createState()=>_DoctorEditorState();
}
class _DoctorEditorState extends State<DoctorEditor>{
  final form=GlobalKey<FormState>();
  final first=TextEditingController(),last=TextEditingController(),phone=TextEditingController(),experience=TextEditingController(),id=TextEditingController(),password=TextEditingController();
  bool busy=false, hide=true;
  bool get creating=>widget.doctor==null;
  String tr(String en,String ar)=>patientTr(context,en,ar);
  @override
  void initState(){super.initState();final d=widget.doctor;if(d!=null){first.text=value(d,'first_name');last.text=value(d,'last_name');phone.text=value(d,'phone_number');experience.text=value(d,'experience');id.text=value(d,'national_id');}}
  @override
  void dispose(){for(final c in [first,last,phone,experience,id,password]){c.dispose();}super.dispose();}
  Future<void> save() async{
    if(busy||!form.currentState!.validate())return;
    setState(()=>busy=true);
    try{
      await widget.api.request(creating?'POST':'PATCH',creating?'/doctors':'/doctors/${widget.doctor!['doctor_id']}',data:{'first_name':first.text.trim(),'last_name':last.text.trim(),'phone_number':normalizeDigits(phone.text),'experience':parseExperience(experience.text)!,if(creating)'national_id':normalizeDigits(id.text),if(creating)'password':password.text});
      if(mounted){password.clear();Navigator.of(context).pop(true);}
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(adminError(e,Localizations.localeOf(context).languageCode=='ar'))));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  Widget field(TextEditingController c,String label,{int max=100,TextInputType? keyboard,bool readOnly=false,String? Function(String?)? validator})=>Padding(padding:const EdgeInsets.only(bottom:16),child:TextFormField(controller:c,enabled:!busy,readOnly:readOnly,maxLength:max,keyboardType:keyboard,decoration:InputDecoration(labelText:label,counterText:''),validator:validator??((v)=>v==null||v.trim().isEmpty?tr('Required','مطلوب'):null)));
  @override
  Widget build(BuildContext context)=>PatientPage(title:creating?tr('Add Doctor','إضافة طبيب'):tr('Edit Doctor','تعديل الطبيب'),child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    field(id,tr('National ID','الرقم الوطني'),max:10,keyboard:TextInputType.number,readOnly:!creating,validator:(v)=>RegExp(r'^[0-9]{10}$').hasMatch(normalizeDigits(v??''))?null:tr('Enter 10 digits','أدخل 10 أرقام')),
    field(first,tr('First Name','الاسم الأول'),max:50),
    field(last,tr('Last Name','اسم العائلة'),max:50),
    field(phone,tr('Phone Number','رقم الهاتف'),max:15,keyboard:TextInputType.phone,validator:(v)=>RegExp(r'^(07[0-9]{8}|\+9627[0-9]{8})$').hasMatch(normalizeDigits(v??''))?null:tr('Enter a valid phone number','أدخل رقم هاتف صحيحاً')),
    field(experience,tr('Experience (years)','سنوات الخبرة'),max:10,keyboard:TextInputType.number,validator:(v)=>parseExperience(v??'')==null?tr('Enter a valid number of years (0 or more)','أدخل عدد سنوات صحيحاً (صفر أو أكثر)'):null),
    if(creating)...[
      TextFormField(controller:password,enabled:!busy,obscureText:hide,autocorrect:false,enableSuggestions:false,maxLength:128,decoration:InputDecoration(labelText:tr('Initial Password','كلمة المرور الأولية'),suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_off:Icons.visibility))),validator:(v)=>(v??'').length<8?tr('At least 8 characters','ثماني خانات على الأقل'):null),
      const SizedBox(height:16),
    ],
    FilledButton(onPressed:busy?null:save,child:Text(busy?tr('Saving...','جاري الحفظ...'):tr('Save','حفظ'))),
  ])));
}

class AdminConversationPage extends StatelessWidget {
  final AdminApi api;
  final Map<String, dynamic> booking;
  const AdminConversationPage({super.key, required this.api, required this.booking});

  @override
  Widget build(BuildContext context) => ConversationPage(
    title: patientTr(context, 'Conversation Review', 'مراجعة المحادثة'),
    subtitle: '${value(booking, 'patient_name')} · ${value(booking, 'doctor_name')}',
    booking: booking,
    viewer: 'Admin',
    fetchMessages: () => api.request('GET', '/conversations/${booking['booking_id']}'),
    errorMessage: adminError,
  );
}

class PatientEditor extends StatefulWidget {
  final AdminApi api;
  const PatientEditor({super.key, required this.api});
  @override
  State<PatientEditor> createState() => _PatientEditorState();
}

class _PatientEditorState extends State<PatientEditor> {
  final form = GlobalKey<FormState>();
  final id = TextEditingController(), first = TextEditingController(),
      last = TextEditingController(), phone = TextEditingController(),
      birth = TextEditingController(), password = TextEditingController();
  String? gender;
  bool busy = false, hide = true;
  String tr(String en, String ar) => patientTr(context, en, ar);

  @override
  void dispose() {
    for (final c in [id, first, last, phone, birth, password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> chooseBirth() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(birth.text) ?? DateTime(2000),
      firstDate: DateTime(1900), lastDate: now,
    );
    if (mounted && selected != null) {
      setState(() => birth.text = selected.toIso8601String().split('T').first);
    }
  }

  Future<void> save() async {
    if (busy || !form.currentState!.validate()) return;
    setState(() => busy = true);
    try {
      await widget.api.request('POST','/patients',data:{
        'national_id': normalizeDigits(id.text),
        'first_name': first.text.trim(),
        'last_name': last.text.trim(),
        'phone_number': normalizeDigits(phone.text),
        'date_of_birth': birth.text,
        'gender': gender,
        'password': password.text,
      });
      if (mounted) {
        password.clear();
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(adminError(e, Localizations.localeOf(context).languageCode == 'ar')),
      ));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(TextEditingController c, String label, int max,
      {TextInputType? keyboard, String? Function(String?)? validate}) => Padding(
    padding: const EdgeInsets.only(bottom:16),
    child: TextFormField(controller:c,enabled:!busy,maxLength:max,keyboardType:keyboard,
      decoration: InputDecoration(labelText:label,counterText:''),
      validator: validate ?? ((v) => (v ?? '').trim().isEmpty ? tr('Required','مطلوب') : null),
    ),
  );

  @override
  Widget build(BuildContext context) => PatientPage(
    title:tr('Add Patient','إضافة مريض'),
    child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      field(id,tr('National ID','الرقم الوطني'),10,keyboard:TextInputType.number,
        validate:(v)=>RegExp(r'^[0-9]{10}$').hasMatch(normalizeDigits(v??''))?null:tr('Enter 10 digits','أدخل 10 أرقام')),
      field(first,tr('First Name','الاسم الأول'),50),
      field(last,tr('Last Name','اسم العائلة'),50),
      field(phone,tr('Phone Number','رقم الهاتف'),15,keyboard:TextInputType.phone,
        validate:(v)=>RegExp(r'^(07[0-9]{8}|\+9627[0-9]{8})$').hasMatch(normalizeDigits(v??''))?null:tr('Enter a valid phone number','أدخل رقم هاتف صحيحاً')),
      TextFormField(controller:birth,enabled:!busy,readOnly:true,onTap:chooseBirth,
        decoration:InputDecoration(labelText:tr('Date of Birth','تاريخ الميلاد'),suffixIcon:const Icon(Icons.calendar_month_outlined)),
        validator:(v)=>(v??'').isEmpty?tr('Select date of birth','اختر تاريخ الميلاد'):null),
      const SizedBox(height:16),
      DropdownButtonFormField<String>(initialValue:gender,isExpanded:true,
        decoration:InputDecoration(labelText:tr('Gender','الجنس')),
        items:[DropdownMenuItem(value:'Male',child:Text(tr('Male','ذكر'))),DropdownMenuItem(value:'Female',child:Text(tr('Female','أنثى')))],
        onChanged:busy?null:(v)=>setState(()=>gender=v),
        validator:(v)=>v==null?tr('Select gender','اختر الجنس'):null),
      const SizedBox(height:16),
      TextFormField(controller:password,enabled:!busy,obscureText:hide,autocorrect:false,enableSuggestions:false,maxLength:128,
        decoration:InputDecoration(labelText:tr('Initial Password','كلمة المرور الأولية'),suffixIcon:IconButton(onPressed:()=>setState(()=>hide=!hide),icon:Icon(hide?Icons.visibility_off:Icons.visibility))),
        validator:(v)=>(v??'').length<8?tr('At least 8 characters','ثماني خانات على الأقل'):null),
      const SizedBox(height:16),
      FilledButton(onPressed:busy?null:save,child:Text(busy?tr('Saving...','جاري الحفظ...'):tr('Create Patient','إنشاء حساب مريض'))),
    ])),
  );
}

class AdminDeleteDialog extends StatefulWidget {
  final AdminApi api;
  final bool doctor;
  final int accountId;
  final String name;
  const AdminDeleteDialog({super.key, required this.api, required this.doctor,
    required this.accountId, required this.name});
  @override
  State<AdminDeleteDialog> createState() => _AdminDeleteDialogState();
}

class _AdminDeleteDialogState extends State<AdminDeleteDialog> {
  final password = TextEditingController();
  bool busy = false;
  String? error;
  String tr(String en,String ar) => patientTr(context,en,ar);
  @override
  void dispose() { password.dispose(); super.dispose(); }

  Future<void> remove() async {
    if (busy) return;
    if (password.text.isEmpty) {
      setState(() => error = tr('Enter your admin password','أدخل كلمة مرور الإدارة'));
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      final section = widget.doctor ? 'doctors' : 'patients';
      await widget.api.request('POST','/$section/${widget.accountId}/delete',data:{
        'current_password':password.text,'confirm':true,
      });
      if (mounted) {
        password.clear();
        Navigator.of(context).pop(true);
      }
    } catch (e) {
      if (!mounted) return;
      final ar = Localizations.localeOf(context).languageCode == 'ar';
      setState(() {
        error = e is ApiException && e.statusCode == 403
            ? tr('Incorrect admin password or access denied.','كلمة مرور الإدارة غير صحيحة أو لا يوجد تصريح.')
            : adminError(e,ar);
      });
    } finally { if (mounted) setState(()=>busy=false); }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title:Text(widget.doctor?tr('Deactivate Doctor?','تعطيل الطبيب؟'):tr('Deactivate Patient?','تعطيل المريض؟')),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      Text('${widget.name} (#${widget.accountId})',style:const TextStyle(fontWeight:FontWeight.bold)),
      const SizedBox(height:10),
      Text(tr('This disables login access and cancels active appointments. Medical reports and historical records are retained.','سيتم تعطيل الدخول وإلغاء المواعيد الفعالة مع الاحتفاظ بالتقارير الطبية والسجلات السابقة.')),
      const SizedBox(height:12),
      const SizedBox(height:10),
      TextField(controller:password,enabled:!busy,obscureText:true,autocorrect:false,enableSuggestions:false,maxLength:128,
        decoration:InputDecoration(labelText:tr('Your Admin Password','كلمة مرور حساب الإدارة'),counterText:'')),
      if(error!=null)...[const SizedBox(height:10),Text(error!,style:TextStyle(color:Theme.of(context).colorScheme.error))],
    ])),
    actions:[
      TextButton(onPressed:busy?null:()=>Navigator.of(context).pop(false),child:Text(tr('Cancel','إلغاء'))),
      FilledButton(onPressed:busy?null:remove,style:FilledButton.styleFrom(backgroundColor:Theme.of(context).colorScheme.error,foregroundColor:Theme.of(context).colorScheme.onError),
        child:Text(busy?tr('Deactivating...','جاري التعطيل...'):tr('Deactivate Account','تعطيل الحساب'))),
    ],
  );
}
