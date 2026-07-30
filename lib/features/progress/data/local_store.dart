import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';

final localStoreProvider = Provider<LocalStore>(
  (ref) => throw StateError('LocalStore doit être initialisé au démarrage.'),
);

abstract interface class LocalStore {
  Map<String, dynamic>? readState();
  Future<void> writeState(Map<String, dynamic> value);
  Future<void> clear();
}

class HiveLocalStore implements LocalStore {
  HiveLocalStore(this._box);

  final Box<dynamic> _box;
  static const _key = 'app_state';

  @override
  Map<String, dynamic>? readState() {
    final value = _box.get(_key);
    if (value is! Map) return null;
    return Map<String, dynamic>.from(value);
  }

  @override
  Future<void> writeState(Map<String, dynamic> value) => _box.put(_key, value);

  @override
  Future<void> clear() => _box.clear();
}

class MemoryLocalStore implements LocalStore {
  Map<String, dynamic>? value;

  @override
  Future<void> clear() async => value = null;

  @override
  Map<String, dynamic>? readState() => value;

  @override
  Future<void> writeState(Map<String, dynamic> value) async {
    this.value = Map<String, dynamic>.from(value);
  }
}
