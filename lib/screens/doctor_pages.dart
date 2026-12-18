import 'package:flutter/material.dart';
import '../services/doctor_api.dart';
import '../services/api_service.dart';
import '../services/medical_report_pdf.dart';
import 'medical_report_template.dart';
import 'patient_page_ui.dart';
import 'conversation_page.dart';

class DoctorListPage extends StatefulWidget {
  final DoctorApi api;
  final String mode;
  const DoctorListPage({super.key,required this.api,required this.mode});
  @override
  State<DoctorListPage> createState()=>_DoctorListPageState();
}
class _DoctorListPageState extends State<DoctorListPage> {
  List<Map<String,dynamic>> rows=[];
  bool loading=true;
  Object? error;
  String filter='upcoming';
  String tr(String en,String ar)=>patientTr(context,en,ar);
  bool get ar=>Localizations.localeOf(context).languageCode=='ar';
  @override
  void initState(){super.initState();load();}
  Future<void> load() async {
    setState((){loading=true;error=null;});
    try {
      var data = await (widget.mode=='reports' ? widget.api.reports() : widget.api.bookings());
      if (widget.mode=='reports' && data.isNotEmpty) {
        final profile = await ApiService.getProfile(widget.api.token);
        data = [for (final report in data) {...report, 'doctor_name': profile['full_name']}];
      }
      if(mounted)setState(()=>rows=data);
    }
    catch(e){if(mounted)setState(()=>error=e);}
    finally{if(mounted)setState(()=>loading=false);}
  }
  Future<void> open(Widget page) async {
    await Navigator.of(context).push(MaterialPageRoute(builder:(_)=>page));
    if(mounted)await load();
  }
  Future<void> action(Map<String,dynamic> b,String action) async {
    final ok=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(
      title:Text(action=='reject'?tr('Reject appointment?','رفض الموعد؟'):action=='complete'?tr('Mark visit completed?','تسجيل الجلسة كمكتملة؟'):tr('Request patient confirmation?','طلب تأكيد المريض؟')),
      content:Text(action=='reject'?tr('The appointment will be rejected and the time released.','سيتم رفض الموعد وإتاحة الوقت للحجز مجدداً.'):action=='complete'?tr('Only mark a visit completed if it took place.','أكمل الجلسة فقط إذا تمت فعلياً.'):tr('The patient can confirm this appointment in My Bookings.','يمكن للمريض تأكيد الموعد في حجوزاتي.')),
      actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text(tr('Back','رجوع'))),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(tr('Continue','متابعة')))]));
    if(!mounted||ok!=true)return;
    setState(()=>loading=true);
    try{
      if(action=='reject') {
        await widget.api.request('POST', '/bookings/${b['booking_id']}/reject', data: {
          'booking_date':b['booking_date'], 'booking_time':b['booking_time'],
          'visit_address':b['visit_address'], 'status':b['status'],
        });
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(tr('Appointment rejected','تم رفض الموعد'))));
      } else {
        await widget.api.action(b,action);
      }
    }
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(doctorError(e,ar))));}
    if(mounted)await load();
  }
  Widget details(Map<String,dynamic> b, {bool showContact = true})=>Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
    if (showContact && b['status'] == 'Confirmed') BookingContactButton(booking: b, token: widget.api.token, viewerIsDoctor: true),
    Text('${tr('Date of birth','تاريخ الميلاد')}: ${b['date_of_birth']??'—'}'),
    Text('${tr('Gender','الجنس')}: ${b['gender']=='Male'?tr('Male','ذكر'):b['gender']=='Female'?tr('Female','أنثى'):'—'}'),
    const SizedBox(height:8), Text(tr('Patient-described medical condition','الحالة الصحية بحسب وصف المريض'),style:const TextStyle(fontWeight:FontWeight.bold)), Text(b['medical_status']?.toString().trim().isNotEmpty==true?b['medical_status'].toString():'—'),
  ]);
  Widget scheduleCard(Map<String,dynamic> b)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    Text(b['patient_name']?.toString()??'',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const SizedBox(height:8), Text('${b['booking_date']} • ${slotLabel(context,b['booking_time'] as String)}'),
    Text(b['status']=='Pending'&&b['confirmation_requested']==true?tr('Waiting for patient confirmation','بانتظار تأكيد المريض'):bookingStatus(context,b['status'] as String),style:const TextStyle(color:patientPrimary,fontWeight:FontWeight.bold)),
    if(!['Cancelled','Rejected'].contains(b['status']))...[const SizedBox(height:8),Text('${tr('Visit address','عنوان الزيارة')}: ${b['visit_address']}'),ExpansionTile(tilePadding:EdgeInsets.zero,title:Text(tr('Patient information','معلومات المريض')),children:[details(b, showContact: false)]),],
    if (b['status'] == 'Confirmed') BookingContactButton(booking: b, token: widget.api.token, viewerIsDoctor: true),
    if(b['can_request']==true) FilledButton(onPressed:()=>action(b,'request-confirmation'),child:Text(tr('Request confirmation','طلب تأكيد الموعد'))),
    if(b['can_reject']==true) OutlinedButton.icon(
      onPressed:()=>action(b,'reject'),
      style:OutlinedButton.styleFrom(foregroundColor:Theme.of(context).colorScheme.error),
      icon:const Icon(Icons.event_busy),label:Text(tr('Reject appointment','رفض الموعد'))),
    if(b['can_complete']==true) FilledButton(onPressed:()=>action(b,'complete'),child:Text(tr('Mark completed','تسجيل الجلسة كمكتملة'))),
    if(b['status']=='Completed') OutlinedButton.icon(onPressed:()=>open(DoctorReportPage(api:widget.api,booking:b)),icon:const Icon(Icons.edit_note),label:Text(tr('Write medical report','كتابة تقرير طبي'))),
    if(['Confirmed','Completed'].contains(b['status'])) OutlinedButton.icon(onPressed:()=>open(DoctorChatPage(api:widget.api,booking:b)),icon:const Icon(Icons.chat_bubble_outline),label:Text(tr('Open chat','فتح المحادثة'))),
  ])));
  Widget reportCard(Map<String,dynamic> r) => MedicalReportCard(key: ValueKey(r['report_id']), report: r);
  @override
  Widget build(BuildContext context){
    final mode=widget.mode;
    final title=switch(mode){'patients'=>tr('My Patients','مرضاي'),'reports'=>tr('Medical Reports','التقارير الطبية'),'messages'=>tr('Messages','المحادثات'),_=>tr('My Schedule','جدول مواعيدي')};
    List<Map<String,dynamic>> visible=rows;
    if(mode=='schedule') visible=rows.where((b)=>filter=='all'||(b['upcoming']==true)==(filter=='upcoming')).toList();
    if(mode=='messages') visible=rows.where((b)=>['Confirmed','Completed'].contains(b['status'])).toList();
    if(mode=='patients') {final unique=<int,Map<String,dynamic>>{};for(final b in rows){if(!['Cancelled','Rejected'].contains(b['status']))unique[b['patient_id'] as int]=b;}visible=unique.values.toList();}
    return PatientPage(title:title,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
      if(mode=='schedule') Wrap(spacing:8,runSpacing:8,children:[for(final item in [('upcoming',tr('Upcoming','القادمة')),('history',tr('Past / other','السابقة / أخرى')),('all',tr('All','الكل'))])ChoiceChip(label:Text(item.$2),selected:filter==item.$1,onSelected:(_)=>setState(()=>filter=item.$1))]),
      if(mode=='reports') Text(tr('Write a new report from a completed appointment in My Schedule.','اكتب تقريراً جديداً من جلسة مكتملة في جدول المواعيد.')),
      if(mode=='messages') Text(tr('Authorized clinic staff may review messages.','قد يراجع الموظفون المخولون الرسائل.')),
      OutlinedButton.icon(onPressed:loading?null:load,icon:const Icon(Icons.refresh),label:Text(tr('Refresh','تحديث'))),const SizedBox(height:14),
      if(loading)const Center(child:CircularProgressIndicator())
      else if(error!=null)PatientLoadError(message:doctorError(error!,ar),retry:load)
      else if(visible.isEmpty)PatientNotice(icon:Icons.event_note_outlined,title:tr('Nothing to display','لا توجد بيانات'),description:tr('Information will appear here when available.','ستظهر المعلومات هنا عند توفرها.'))
      else for(final b in visible) ...[
        if(mode=='reports')reportCard(b)
        else if(mode=='patients')Card(child:ExpansionTile(title:Text(b['patient_name']?.toString()??''),children:[Padding(padding:const EdgeInsets.all(16),child:details(b))]))
        else if(mode=='messages')Card(child:ListTile(title:Text(b['patient_name']?.toString()??''),subtitle:Text('${b['booking_date']} • ${bookingStatus(context,b['status'] as String)}'),trailing:const Icon(Icons.chat_bubble_outline),onTap:()=>open(DoctorChatPage(api:widget.api,booking:b))))
        else scheduleCard(b),
      ],
    ]));
  }
}

class DoctorReportPage extends StatefulWidget {
  final DoctorApi api;final Map<String,dynamic> booking;
  const DoctorReportPage({super.key,required this.api,required this.booking});
  @override State<DoctorReportPage> createState()=>_DoctorReportPageState();
}
class _DoctorReportPageState extends State<DoctorReportPage>{
  final form=GlobalKey<FormState>(); final diagnosis=TextEditingController(),treatment=TextEditingController(),recommendations=TextEditingController();bool saving=false;
  String tr(String en,String ar)=>patientTr(context,en,ar);
  @override void dispose(){diagnosis.dispose();treatment.dispose();recommendations.dispose();super.dispose();}
  Future<void> save()async{
    if(saving||!form.currentState!.validate())return;setState(()=>saving=true);
    try{await widget.api.report(widget.booking['booking_id'] as int,diagnosis.text.trim(),treatment.text.trim(),recommendations.text.trim());if(mounted)Navigator.pop(context,true);}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(doctorError(e,Localizations.localeOf(context).languageCode=='ar'))));}
    finally{if(mounted)setState(()=>saving=false);}
  }
  Widget field(TextEditingController c,String label,{bool requiredField=true})=>TextFormField(controller:c,enabled:!saving,maxLength:4000,minLines:3,maxLines:6,decoration:InputDecoration(labelText:label,alignLabelWithHint:true),validator:(v)=>requiredField&&(v??'').trim().isEmpty?tr('Required field','حقل إلزامي'):null);
  @override Widget build(BuildContext context)=>PatientPage(title:tr('Write medical report','كتابة تقرير طبي'),child:Form(key:form,child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
    const Text('Physiotherapy Facilities', style: TextStyle(color:patientPrimary,fontSize:23,fontWeight:FontWeight.bold)),
    Text(MedicalReportTemplate.title(Localizations.localeOf(context).languageCode=='ar'),style:const TextStyle(fontSize:17)),
    const Divider(color:patientPrimary,height:28),
    Text(tr('Patient name','اسم المريض'),style:const TextStyle(color:Colors.black54)),
    Text(widget.booking['patient_name']?.toString()??'',style:const TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const SizedBox(height:8),Text('${tr('Visit date','تاريخ الزيارة')}: ${widget.booking['booking_date']}'),
    const SizedBox(height:20),
    field(diagnosis,tr('01 — Diagnosis *','01 — التشخيص *')),const SizedBox(height:12),
    field(treatment,tr('02 — Treatment *','02 — العلاج *')),const SizedBox(height:12),
    field(recommendations,tr('03 — Recommendations','03 — التوصيات'),requiredField:false),const SizedBox(height:12),
    Text(tr('Diagnosis and treatment are required. Recommendations are optional.','التشخيص والعلاج إلزاميان والتوصيات اختيارية.')),
    const SizedBox(height:12),
    FilledButton(onPressed:saving?null:save,child:saving?const SizedBox(height:22,width:22,child:CircularProgressIndicator(strokeWidth:2)):Text(tr('Save report','حفظ التقرير'))),
  ])));
}

class DoctorChatPage extends StatelessWidget {
  final DoctorApi api;
  final Map<String, dynamic> booking;
  const DoctorChatPage({super.key, required this.api, required this.booking});

  @override
  Widget build(BuildContext context) {
    final id = booking['booking_id'] as int;
    return ConversationPage(
      title: booking['patient_name']?.toString() ?? patientTr(context, 'Patient', 'المريض'),
      booking: booking,
      viewer: 'Doctor',
      fetchMessages: () => api.messages(id),
      sendMessage: (text) => api.send(id, text),
      errorMessage: doctorError,
    );
  }
}
