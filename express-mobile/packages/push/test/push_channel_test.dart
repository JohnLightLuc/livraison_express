import 'package:flutter_test/flutter_test.dart';
import 'package:push/push.dart';

void main() {
  test('les identifiants des canaux sont ceux du serveur', () {
    expect(PushChannel.requests.id, 'express_requests');
    expect(PushChannel.updates.id, 'express_updates');
    expect(PushChannel.requests.ringtone, isTrue);
    expect(PushChannel.updates.ringtone, isFalse);
    expect(PushChannel.ringtoneSound, 'course');
  });
}
