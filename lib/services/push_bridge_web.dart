import 'dart:convert';
import 'dart:js_interop';
@JS('clinicPushPrepare')
external JSPromise<JSString> _prepare();
@JS('clinicPushEnable')
external JSPromise<JSString> _enable(JSString key);
@JS('clinicPushDisable')
external JSPromise<JSString> _disable();
Future<bool> preparePush() async {
  try { return (await _prepare().toDart).toDart == 'ready'; }
  catch (_) { return false; }
}
Future<Map<String,dynamic>> enablePush(String key) async =>
    Map<String,dynamic>.from(jsonDecode((await _enable(key.toJS).toDart).toDart) as Map);
Future<void> disablePush() async { await _disable().toDart; }
