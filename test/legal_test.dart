import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shubhakaryam/config.dart';

/// The legal texts and their details stay in step with the app.
void main() {
  final details = jsonDecode(File('assets/legal/details.json').readAsStringSync()) as Map<String, dynamic>;

  test('the terms version in the app matches the legal files', () {
    expect(details['version'], termsVersion);
  });

  test('every {{placeholder}} in the legal texts has a value', () {
    for (final f in ['assets/legal/terms.md', 'assets/legal/privacy.md']) {
      final keys = RegExp(r'\{\{(\w+)\}\}').allMatches(File(f).readAsStringSync()).map((m) => m[1]).toSet();
      expect(keys.difference(details.keys.toSet()), isEmpty, reason: f);
    }
  });

  test('the terms state the rules the app enforces', () {
    final t = File('assets/legal/terms.md').readAsStringSync();
    expect(t, contains('takes no commission from poojaris'));
    expect(t, contains('5 plates for every 100 plates (5%)'));
    expect(t, contains('8% on emergency bookings'));
    expect(t, contains('first function through Shubhakaryam is done'));
    expect(t, contains('within 12 hours'));
    expect(t, contains('Delete my account'));
  });
}
