import 'dart:convert';

import 'package:drishti/core/models/profile.dart';
import 'package:drishti/features/share/share_screens.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

String _code(Map<String, dynamic> json) =>
    ProfileCodec.prefix + base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');

Map<String, dynamic> _valid() => {
  'name': 'Meera',
  'date': '1994-03-03',
  'h': 18,
  'm': 45,
  'acc': 'exact',
  'place': {'name': 'Pune', 'region': 'Maharashtra', 'cc': 'IN', 'lat': 18.52, 'lon': 73.86, 'tz': 'Asia/Kolkata'},
};

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('a real shared profile round-trips', () {
    final p = Profile(
      id: 'x',
      name: 'Aarav',
      birthDate: DateTime(1992, 8, 15),
      birthHour: 10,
      birthMinute: 30,
      timeAccuracy: TimeAccuracy.exact,
      place: const Place(name: 'Mumbai', latitude: 19.07, longitude: 72.88, timezoneId: 'Asia/Kolkata'),
      isSelf: true,
      notes: 'private',
    );
    final back = ProfileCodec.decode(ProfileCodec.encode(p))!;
    expect(back.name, 'Aarav');
    expect(back.birthHour, 10);
    expect(back.place!.timezoneId, 'Asia/Kolkata');
    expect(back.isSelf, isFalse);
    expect(back.notes, isEmpty);
  });

  test('a code cannot mark itself as "me" or carry notes and life events', () {
    final p = ProfileCodec.decode(_code({
      ..._valid(),
      'self': true,
      'notes': 'hidden text',
      'rel': 'spouse',
      'events': [
        {'type': 'marriage', 'date': '2020-01-01'},
      ],
    }))!;
    expect(p.isSelf, isFalse);
    expect(p.notes, isEmpty);
    expect(p.relation, isEmpty);
    expect(p.lifeEvents, isEmpty);
  });

  test('impossible values are rejected', () {
    Map<String, dynamic> withPlace(Map<String, dynamic> change) => {
      ..._valid(),
      'place': {...(_valid()['place'] as Map<String, dynamic>), ...change},
    };
    final bad = <Map<String, dynamic>>[
      withPlace({'tz': 'Nowhere/Fake'}),
      withPlace({'lat': 1000}),
      withPlace({'lon': -500}),
      {..._valid(), 'h': 99},
      {..._valid(), 'm': -1},
      {..._valid(), 'off': 100000},
      {..._valid(), 'date': '0005-01-01'},
      {..._valid(), 'name': '   '},
      {..._valid(), 'name': 'x' * 500},
    ];
    for (final json in bad) {
      expect(ProfileCodec.decode(_code(json)), isNull, reason: jsonEncode(json));
    }
    expect(ProfileCodec.decode(_code(_valid())), isNotNull);
  });

  test('garbage is rejected without throwing', () {
    expect(ProfileCodec.decode('hello'), isNull);
    expect(ProfileCodec.decode('${ProfileCodec.prefix}!!!not base64'), isNull);
    expect(ProfileCodec.decode('${ProfileCodec.prefix}${base64Url.encode(utf8.encode('[1,2]'))}'), isNull);
  });
}
