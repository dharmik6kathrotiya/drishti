import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// Lessons marked as done, kept only on this device in their own Hive box.
/// Bundled lessons use their id; feed lessons use `feed:<id>`.
class LearnProgressNotifier extends AsyncNotifier<Set<String>> {
  static const boxName = 'learn';
  static const _key = 'done';

  Box<String>? _box;

  Future<Box<String>> _open() async => _box ??= await Hive.openBox<String>(boxName);

  Set<String> _read() {
    final raw = _box!.get(_key);
    if (raw == null) return {};
    try {
      return {...(jsonDecode(raw) as List).whereType<String>()};
    } catch (_) {
      return {};
    }
  }

  @override
  Future<Set<String>> build() async {
    await _open();
    return _read();
  }

  /// Marks [id] as done, or clears the mark.
  Future<void> setDone(String id, bool done) async {
    final box = await _open();
    final next = {..._read()};
    if (done) {
      next.add(id);
    } else {
      next.remove(id);
    }
    await box.put(_key, jsonEncode(next.toList()..sort()));
    state = AsyncData(next);
  }
}

final learnProgressProvider = AsyncNotifierProvider<LearnProgressNotifier, Set<String>>(LearnProgressNotifier.new);
