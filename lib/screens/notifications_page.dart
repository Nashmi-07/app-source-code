import 'dart:async';

import 'package:flutter/material.dart';

import '../services/api_service.dart';

const _notificationRefreshInterval = Duration(seconds: 15);

class NotificationBell extends StatefulWidget {
  final String token;
  const NotificationBell({super.key, required this.token});
  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> {
  Timer? timer;
  int unread = 0;
  bool busy = false, initialized = false;
  @override
  void initState() {
    super.initState();
    refresh();
    timer = Timer.periodic(_notificationRefreshInterval, (_) => refresh());
  }

  Future<void> refresh() async {
    if (busy) return;
    busy = true;
    try {
      final data = await ApiService.request(
        'GET',
        '/notifications',
        token: widget.token,
      );
      if (mounted) {
        final count = data['unread'];
        final next = count is num ? count.toInt() : int.parse(count.toString());
        if (initialized &&
            next > unread &&
            ModalRoute.of(context)?.isCurrent == true) {
          final ar = Localizations.localeOf(context).languageCode == 'ar';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                ar ? 'لديك إشعار جديد' : 'You have a new notification',
              ),
            ),
          );
        }
        setState(() {
          unread = next;
          initialized = true;
        });
      }
    } catch (_) {
    } finally {
      busy = false;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: Localizations.localeOf(context).languageCode == 'ar'
        ? 'الإشعارات'
        : 'Notifications',
    icon: Badge(
      isLabelVisible: unread > 0,
      label: Text(unread > 99 ? '99+' : '$unread'),
      child: const Icon(Icons.notifications_outlined),
    ),
    onPressed: () async {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => NotificationsPage(token: widget.token),
        ),
      );
      if (mounted) refresh();
    },
  );
}

class NotificationsPage extends StatefulWidget {
  final String token;
  const NotificationsPage({super.key, required this.token});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> rows = [];
  bool working = false, loading = true, failed = false, more = true;
  Timer? timer;
  String tr(String en, String ar) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;
  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(_notificationRefreshInterval, (_) => load());
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> load({bool older = false}) async {
    if (working) return;
    working = true;
    try {
      final suffix = older && rows.isNotEmpty
          ? '?before_id=${rows.last['notification_id']}'
          : '';
      final result = await ApiService.request(
        'GET',
        '/notifications$suffix',
        token: widget.token,
      );
      final items = (result['notifications'] as List)
          .map((r) => Map<String, dynamic>.from(r as Map))
          .toList();
      if (!mounted) return;
      setState(() {
        if (older) {
          rows = [...rows, ...items];
          more = items.length == 50;
        } else {
          final fetchedIds = items.map((row) => row['notification_id']).toSet();
          final hasOverlap = rows.any(
            (row) => fetchedIds.contains(row['notification_id']),
          );
          if (items.length == 50 && hasOverlap && rows.isNotEmpty) {
            final oldestFetched = items.last['notification_id'] as num;
            final oldestLoaded = rows.last['notification_id'] as num;
            if (oldestLoaded < oldestFetched) {
              rows = [
                ...items,
                ...rows.where(
                  (row) => (row['notification_id'] as num) < oldestFetched,
                ),
              ];
            } else {
              rows = items;
            }
          } else {
            rows = items;
            more = items.length == 50;
          }
        }
        failed = false;
      });
    } catch (_) {
      if (mounted) setState(() => failed = true);
    } finally {
      working = false;
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> markAll() async {
    if (rows.isEmpty || working) return;
    working = true;
    try {
      await ApiService.request(
        'POST',
        '/notifications/read',
        token: widget.token,
        data: {'through_id': rows.first['notification_id']},
      );
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr('Could not update notifications', 'تعذر تحديث الإشعارات'),
            ),
          ),
        );
    } finally {
      working = false;
    }
    if (mounted) await load();
  }

  (String, IconData) presentation(Map<String, dynamic> row) {
    final kind = row['kind'];
    final count = row['warning_number'];
    return switch (kind) {
      'booking_requested' => (
        tr('New booking request', 'طلب حجز جديد'),
        Icons.calendar_month,
      ),
      'booking_changed' => (
        tr('Appointment rescheduled', 'تم تعديل الموعد'),
        Icons.edit_calendar,
      ),
      'booking_cancelled' => (
        tr('Appointment cancelled', 'تم إلغاء الموعد'),
        Icons.event_busy,
      ),
      'confirmation_requested' => (
        tr('Please confirm your appointment', 'يرجى تأكيد موعدك'),
        Icons.event_available,
      ),
      'booking_confirmed' => (
        tr('Appointment confirmed', 'تم تأكيد الموعد'),
        Icons.check_circle_outline,
      ),
      'booking_completed' => (
        tr('Appointment completed', 'تم إكمال الموعد'),
        Icons.task_alt,
      ),
      'booking_rejected' => (
        tr(
          'Booking rejected — warning $count/5',
          'تم رفض الحجز — إنذار $count/5',
        ),
        Icons.warning_amber,
      ),
      'booking_blocked' => (
        tr('Booking access suspended', 'تم حظر الحجز'),
        Icons.block,
      ),
      'booking_unblocked' => (
        tr('Booking access restored', 'تم رفع حظر الحجز'),
        Icons.lock_open,
      ),
      'new_message' => (
        tr('New message', 'رسالة جديدة'),
        Icons.chat_bubble_outline,
      ),
      'new_report' => (
        tr('New medical report available', 'تقرير طبي جديد متاح'),
        Icons.description_outlined,
      ),
      'appointment_reminder_24h' => (
        tr('Appointment reminder: You have an upcoming appointment within 24 hours.',
            'تذكير بالحجز: لديك موعد خلال 24 ساعة.'),
        Icons.event_note,
      ),
      'appointment_reminder_1h' => (
        tr('Appointment reminder: You have an appointment within one hour.',
            'تذكير بالحجز: لديك موعد خلال ساعة.'),
        Icons.event_note,
      ),
      _ => (tr('New update', 'تحديث جديد'), Icons.notifications_outlined),
    };
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr('Notifications', 'الإشعارات')),
      actions: [
        IconButton(
          onPressed: () => load(),
          tooltip: tr('Refresh', 'تحديث'),
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          onPressed: working ? null : markAll,
          tooltip: tr('Mark all as read', 'تحديد الكل كمقروء'),
          icon: const Icon(Icons.done_all),
        ),
      ],
    ),
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: () => load(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                if (failed)
                  TextButton(
                    onPressed: () => load(),
                    child: Text(
                      tr('Could not load. Retry', 'تعذر التحميل. أعد المحاولة'),
                    ),
                  ),
                if (rows.isEmpty && !failed)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        tr('No notifications yet', 'لا توجد إشعارات بعد'),
                      ),
                    ),
                  ),
                for (final row in rows)
                  Builder(
                    builder: (context) {
                      final (title, icon) = presentation(row);
                      final unread =
                          row['is_read'] != 1 && row['is_read'] != true;
                      final stamp = DateTime.tryParse(
                        row['created_at'].toString(),
                      )?.toLocal();
                      final ref = row['reference_id'];
                      return Card(
                        color: unread
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                        child: ListTile(
                          leading: CircleAvatar(child: Icon(icon)),
                          title: Text(
                            title,
                            style: TextStyle(
                              fontWeight: unread
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (ref != null)
                                '${tr('Reference', 'المرجع')} #$ref',
                              if (stamp != null)
                                '${MaterialLocalizations.of(context).formatShortDate(stamp)} • ${TimeOfDay.fromDateTime(stamp).format(context)}',
                            ].join('\n'),
                          ),
                          trailing: unread
                              ? const Icon(Icons.circle, size: 9)
                              : null,
                        ),
                      );
                    },
                  ),
                if (more && rows.isNotEmpty)
                  TextButton(
                    onPressed: working ? null : () => load(older: true),
                    child: Text(
                      tr('Load older notifications', 'تحميل إشعارات أقدم'),
                    ),
                  ),
              ],
            ),
          ),
  );
}
