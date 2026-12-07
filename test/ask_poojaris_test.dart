import 'package:flutter_test/flutter_test.dart';

import 'package:shubhakaryam/data/booking_repository.dart';
import 'package:shubhakaryam/models/models.dart';

/// "Ask all poojaris": one request, sealed replies, the family chooses.
void main() {
  late MockBookingRepository repo;
  setUp(() => repo = MockBookingRepository(simulateOthers: false));
  tearDown(() => repo.dispose());

  DateTime inDays(int d, int hour) {
    final t = DateTime.now().add(Duration(days: d));
    return DateTime(t.year, t.month, t.day, hour);
  }

  PoojariRequestDraft draft({DateTime? at, String notes = ''}) => PoojariRequestDraft(
      poojaType: 'satyanarayana_vratham', eventAt: at ?? inDays(9, 10), locality: 'Nagarajupet', notes: notes);

  test('the request reaches every free poojari who does that pooja', () async {
    final m = await repo.matchingPoojaris('satyanarayana_vratham', inDays(9, 10));
    expect(m.map((x) => x.providerId), containsAll(['p1', 'p2']));
    expect(m.firstWhere((x) => x.providerId == 'p1').dakshina, 3100, reason: 'his own listed dakshina');

    expect(await repo.createPoojariRequest(draft(at: DateTime.now().add(const Duration(hours: 5)))),
        contains('use Emergency'));
    expect(await repo.createPoojariRequest(draft(notes: 'call me on 98480 12345')), contains('not allowed'));
    expect(await repo.createPoojariRequest(draft()), isNull);
    final r = repo.myPoojariRequests.first;
    expect(r.invitedCount, m.length);
    expect(r.replyDeadline.difference(r.createdAt).inHours, 12);
  });

  test('replies are sealed; the family picks one; no commission; numbers hidden from the family', () async {
    expect(await repo.createPoojariRequest(draft()), isNull);
    final id = repo.myPoojariRequests.first.id;

    // Poojari p1 replies with his own dakshina.
    repo.switchDemoRole(UserRole.provider);
    expect(repo.poojariInbox.map((r) => r.id), contains(id));
    expect(repo.myPoojariInviteStatus(id), InviteStatus.invited);
    expect(await repo.replyPoojariRequest(id, 3500, 'whatsapp me'), contains('not allowed'));
    expect(await repo.replyPoojariRequest(id, 3500, 'Will bring the kalasam'), isNull);
    expect(repo.myPoojariInviteStatus(id), InviteStatus.quoted);
    expect(repo.repliesFor(id).map((q) => q.providerId), ['p1'], reason: 'he sees only his own reply');

    // The family sees every reply and chooses.
    repo.switchDemoRole(UserRole.customer);
    final mine = repo.repliesFor(id).firstWhere((q) => q.providerId == 'p1');
    expect(mine.dakshina, 3500);
    expect(await repo.selectPoojariReply(mine.id), isNull);
    final r = repo.poojariRequest(id)!;
    expect(r.status, ChefRequestStatus.booked);
    final b = repo.myBookings.firstWhere((x) => x.id == r.bookingId);
    expect(b.status, BookingStatus.confirmed);
    expect(b.price, 3500);
    expect(b.providerPhone, isNull, reason: 'the family calls through Shubhakaryam');
    expect(await repo.cancelPoojariRequest(id), isNotNull);

    // The poojari is booked and sees the family's number.
    repo.switchDemoRole(UserRole.provider);
    expect(repo.myPoojariInviteStatus(id), InviteStatus.selected);
    expect(repo.notifications.first.kind, 'poojari_selected');
    expect(repo.incomingRequests.firstWhere((x) => x.id == r.bookingId).customerPhone, isNotNull);
  });

  test('a poojari can decline, and the family can cancel', () async {
    expect(await repo.createPoojariRequest(draft()), isNull);
    final id = repo.myPoojariRequests.first.id;
    repo.switchDemoRole(UserRole.provider);
    expect(await repo.declinePoojariRequest(id), isNull);
    expect(repo.myPoojariInviteStatus(id), InviteStatus.declined);
    expect(await repo.replyPoojariRequest(id, 3000, ''), isNotNull);
    repo.switchDemoRole(UserRole.customer);
    expect(await repo.cancelPoojariRequest(id), isNull);
    expect(repo.poojariRequest(id)!.status, ChefRequestStatus.cancelled);
  });

  test('at most 3 open requests', () async {
    for (var i = 0; i < 3; i++) {
      expect(await repo.createPoojariRequest(draft(at: inDays(9 + i, 10))), isNull);
    }
    expect(await repo.createPoojariRequest(draft(at: inDays(15, 10))), contains('3 open requests'));
  });

  test('contact details are blocked in what chefs and families write', () {
    expect(hasContactInfo('Call 9848012345'), isTrue);
    expect(hasContactInfo('mail me a@b.in'), isTrue);
    expect(hasContactInfo('see www.example.com'), isTrue);
    expect(hasContactInfo('WhatsApp please'), isTrue);
    expect(hasContactInfo('300 plates, lunch at 12'), isFalse);
  });
}
