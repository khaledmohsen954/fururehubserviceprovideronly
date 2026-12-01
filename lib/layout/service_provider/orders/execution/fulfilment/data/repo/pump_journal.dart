import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class PumpJournal {
  Future<bool> pending(String id);
  Future<void> remember(String id);
  Future<void> clear(String id);
}

class SecurePumpJournal implements PumpJournal {
  SecurePumpJournal(this.storage, this.owner);
  final FlutterSecureStorage storage;
  final String owner;
  String _key(String id) =>
      'fh_pending_pump_${Uri.encodeComponent(owner)}_${Uri.encodeComponent(id)}';
  @override
  Future<bool> pending(String id) async =>
      await storage.read(key: _key(id)) == '1';
  @override
  Future<void> remember(String id) => storage.write(key: _key(id), value: '1');
  @override
  Future<void> clear(String id) => storage.delete(key: _key(id));
}
