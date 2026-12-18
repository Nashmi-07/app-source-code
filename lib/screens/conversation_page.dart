import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'patient_page_ui.dart';

/// Shared chat layout. Access and send permissions are still enforced by the API.
class ConversationPage extends StatefulWidget {
  final String title;
  final String? subtitle;
  final Map<String, dynamic> booking;
  final String viewer;
  final Future<Map<String, dynamic>> Function() fetchMessages;
  final Future<void> Function(String)? sendMessage;
  final String Function(Object, bool) errorMessage;

  const ConversationPage({super.key, required this.title, this.subtitle,
    required this.booking, required this.viewer, required this.fetchMessages,
    this.sendMessage, required this.errorMessage});

  @override
  State<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends State<ConversationPage> {
  final _draft = TextEditingController();
  final _scroll = ScrollController();
  List<Map<String, dynamic>> _messages = [];
  Timer? _timer;
  bool _loaded = false, _fetching = false, _sending = false, _canSend = false;
  Object? _error;
  bool get _ar => Localizations.localeOf(context).languageCode == 'ar';
  String tr(String en, String ar) => patientTr(context, en, ar);

  @override
  void initState() {
    super.initState();
    _load();
    _timer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (!mounted || _sending || _fetching) return;
      if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) return;
      if (ModalRoute.of(context)?.isCurrent != true) return;
      _load();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_fetching || !mounted) return;
    setState(() => _fetching = true);
    try {
      final data = await widget.fetchMessages();
      final rows = (data['messages'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map)).toList();
      if (!mounted) return;
      setState(() {
        _messages = rows;
        _loaded = true;
        _error = null;
        _canSend = widget.sendMessage != null && data['can_send'] == true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _canSend = false;
        if (e is ApiException && [401, 403, 404].contains(e.statusCode)) {
          _messages = [];
          _loaded = false;
        }
      });
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  void _latest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) {
        _scroll.animateTo(0, duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final text = _draft.text.trim();
    final send = widget.sendMessage;
    if (send == null || !_canSend || _fetching || _sending || text.isEmpty) return;
    setState(() => _sending = true);
    try {
      await send(text);
      if (!mounted) return;
      _draft.clear();
      await _load();
      if (mounted) _latest();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.errorMessage(e, _ar))));
      // Refresh permissions and server history; never automatically resend.
      await _load();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  DateTime? _date(Map<String, dynamic> row) => DateTime.tryParse(row['sent_at']?.toString() ?? '');
  String _dayKey(Map<String, dynamic> row) => (row['sent_at']?.toString() ?? '').split(' ').first;
  String _dayLabel(Map<String, dynamic> row) {
    final date = _date(row);
    return date == null ? _dayKey(row) : MaterialLocalizations.of(context).formatMediumDate(date);
  }
  String _time(Map<String, dynamic> row) {
    final date = _date(row);
    return date == null ? (row['sent_at']?.toString() ?? '') : MaterialLocalizations.of(context)
      .formatTimeOfDay(TimeOfDay.fromDateTime(date), alwaysUse24HourFormat: false);
  }

  Widget _bubble(Map<String, dynamic> row, double maxWidth) {
    final doctor = row['sender_type'] == 'Doctor';
    final mine = row['sender_type'] == widget.viewer;
    final end = widget.viewer == 'Admin' ? doctor : mine;
    final dark = end;
    final foreground = dark ? Colors.white : const Color(0xFF172F2D);
    final sender = mine ? tr('You', 'أنت') : doctor ? tr('Doctor', 'الطبيب') : tr('Patient', 'المريض');
    return Align(
      alignment: end ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth * .79),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 8),
          decoration: BoxDecoration(
            color: dark ? patientPrimary : Colors.white,
            border: dark ? null : Border.all(color: const Color(0xFFDFEAE7)),
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(20), topEnd: const Radius.circular(20),
              bottomStart: Radius.circular(end ? 20 : 5), bottomEnd: Radius.circular(end ? 5 : 20),
            ),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(sender, style: TextStyle(color: dark ? const Color(0xFFD0F2EC) : patientPrimary, fontSize: 11, fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            SelectableText(row['message']?.toString() ?? '', style: TextStyle(color: foreground, fontSize: 15, height: 1.42)),
            const SizedBox(height: 5),
            Align(alignment: AlignmentDirectional.centerEnd, widthFactor: 1,
              child: Text(_time(row), style: TextStyle(fontSize: 10, color: dark ? const Color(0xFFD0F2EC) : const Color(0xFF657976)))),
          ]),
        ),
      ),
    );
  }

  Widget _history() {
    if (!_loaded) {
      if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(24), child: PatientLoadError(message: widget.errorMessage(_error!, _ar), retry: _load)));
      return const Center(child: CircularProgressIndicator());
    }
    if (_messages.isEmpty) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
      const CircleAvatar(radius: 32, backgroundColor: Color(0xFFDCEFEA), child: Icon(Icons.forum_outlined, size: 30, color: patientPrimary)),
      const SizedBox(height: 14),
      Text(tr('No messages yet', 'لا توجد رسائل بعد'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      const SizedBox(height: 6),
      Text(_canSend ? tr('Start the conversation with a message.', 'ابدأ المحادثة بإرسال رسالة.') : tr('Messages will appear here.', 'ستظهر الرسائل هنا.'), textAlign: TextAlign.center),
    ])));
    return LayoutBuilder(builder: (context, constraints) => ListView.builder(
      controller: _scroll, reverse: true, keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18), itemCount: _messages.length,
      itemBuilder: (context, index) {
        final i = _messages.length - 1 - index;
        final row = _messages[i];
        final newDay = i == 0 || _dayKey(row) != _dayKey(_messages[i - 1]);
        return Column(children: [
          if (newDay && _dayKey(row).isNotEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: DecoratedBox(
            decoration: BoxDecoration(color: const Color(0xFFE0EBE8), borderRadius: BorderRadius.circular(20)),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), child: Text(_dayLabel(row), style: const TextStyle(fontSize: 11, color: Color(0xFF435C57), fontWeight: FontWeight.w600))),
          )),
          _bubble(row, (constraints.maxWidth - 32).clamp(0.0, double.infinity).toDouble()),
        ]);
      },
    ));
  }

  Widget _composer() {
    if (!_loaded || _error != null) return const SizedBox.shrink();
    if (!_canSend) return Container(
      color: Colors.white, padding: const EdgeInsets.all(16),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Icon(Icons.lock_outline, size: 18, color: patientPrimary), const SizedBox(width: 8),
        Flexible(child: Text(tr('Read-only conversation', 'المحادثة للقراءة فقط'))),
      ]),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFDCE8E5)))),
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Expanded(child: TextField(
          controller: _draft, enabled: !_sending, minLines: 1, maxLines: 5, maxLength: 2000,
          textCapitalization: TextCapitalization.sentences, onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: tr('Write a message…', 'اكتب رسالة…'), counterText: '', filled: true,
            fillColor: const Color(0xFFF1F6F4), contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
          ),
        )),
        const SizedBox(width: 8),
        SizedBox(width: 48, height: 48, child: Material(
          color: _draft.text.trim().isEmpty || _sending || _fetching ? const Color(0xFFDCE8E5) : patientPrimary,
          shape: const CircleBorder(),
          child: IconButton(tooltip: tr('Send', 'إرسال'), onPressed: _sending || _fetching || _draft.text.trim().isEmpty ? null : _send,
            icon: _sending ? const SizedBox(width: 19, height: 19, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send_rounded, color: Colors.white)),
        )),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF1F6F4),
    appBar: AppBar(
      backgroundColor: Colors.white, surfaceTintColor: Colors.transparent,
      titleSpacing: 0,
      title: Row(children: [
        CircleAvatar(backgroundColor: const Color(0xFFDCEFEA), child: Icon(widget.viewer == 'Admin' ? Icons.forum_outlined : Icons.person_outline, color: patientPrimary)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          Text(widget.subtitle ?? '${tr('Appointment', 'الموعد')} #${widget.booking['booking_id']}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Color(0xFF657976))),
        ])),
      ]),
      actions: [IconButton(tooltip: tr('Refresh', 'تحديث'), onPressed: _fetching || _sending ? null : _load, icon: const Icon(Icons.refresh_rounded))],
    ),
    body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: Column(children: [
      Container(width: double.infinity, color: const Color(0xFFE4F1ED), padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9), child: Row(children: [
        const Icon(Icons.info_outline, size: 17, color: patientPrimary), const SizedBox(width: 8),
        Expanded(child: Text(widget.viewer == 'Admin' ? tr('Read-only clinic review', 'مراجعة العيادة للقراءة فقط') : tr('Authorized clinic staff may review messages. Not for emergencies.', 'قد يراجع الموظفون المخولون الرسائل. ليست للطوارئ.'), style: const TextStyle(fontSize: 11, color: Color(0xFF365F57)))),
      ])),
      if (_fetching && _loaded) const LinearProgressIndicator(minHeight: 2),
      if (_error != null && _loaded) Container(color: const Color(0xFFFFF0D8), width: double.infinity, padding: const EdgeInsets.all(10), child: Text(tr('Could not refresh. Showing previous messages.', 'تعذر التحديث. يتم عرض الرسائل السابقة.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12))),
      Expanded(child: _history()),
      _composer(),
    ])))),
  );
}
