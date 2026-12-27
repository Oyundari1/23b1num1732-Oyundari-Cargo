import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'
    show FirebaseAuth, FirebaseAuthException;
import 'package:flutter/foundation.dart' show debugPrint;

import '../../models/app_user.dart';
import '../../models/cargo.dart';

// Firebase дэх хуулбар. Алдаа гарвал апп SQLite-ээр үргэлжилнэ
class CloudRepository {
  CloudRepository(this._auth, this._db);
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  // Бичихээс өмнө нэвтрэлт дуусахыг хүлээнэ.
  Future<void> _session = Future.value();

  // Нэвтэрнэ. Үүлэнд бүртгэлгүй хэрэглэгч бол шинээр үүсгэнэ
  Future<void> signIn(AppUser user, String password) =>
      _session = _safely('${user.phone} нэвтэрлээ', () async {
        final email = '${user.phone}@cargo.app';
        try {
          await _auth.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        } on FirebaseAuthException catch (e) {
          final notFound =
              e.code == 'invalid-credential' || e.code == 'user-not-found';
          if (user.isAdmin || !notFound) rethrow;
          await _auth.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        }
        if (user.isAdmin) return; // админы баримтыг Console-оос үүсгэсэн

        final doc = _db.collection('users').doc(_auth.currentUser!.uid);
        if (!(await doc.get()).exists) {
          await doc.set({
            'name': user.name,
            'phone': user.phone,
            'role': UserRole.customer.name,
          });
        }
      });

  Future<void> signOut() => _safely('гарлаа', _auth.signOut);

  // Хэрэглэгч

  Future<void> createCargo(Cargo cargo) => _write(
    '${cargo.trackCode} нэмлээ',
    (uid) => _doc(cargo.trackCode).set(_newCargo(uid, cargo)),
  );

  // Трак код нь баримтын id тул код солигдвол хуучныг устгаж, шинийг үүсгэнэ
  Future<void> updateCargo(Cargo before, Cargo after) =>
      _write('${after.trackCode} заслаа', (uid) {
        if (before.trackCode == after.trackCode) {
          return _doc(after.trackCode)
              .update({'description': after.description});
        }
        final batch = _db.batch()
          ..delete(_doc(before.trackCode))
          ..set(_doc(after.trackCode), _newCargo(uid, after));
        return batch.commit();
      });

  Future<void> deleteCargo(Cargo cargo) => _write(
    '${cargo.trackCode} устгалаа',
    (_) => _doc(cargo.trackCode).delete(),
  );

  // Админ

  Future<void> saveWeight(Cargo cargo) => _write(
    '${cargo.trackCode} жин',
    (_) =>
        _doc(cargo.trackCode)
            .update({'weightKg': cargo.weightKg, 'price': cargo.price}),
  );

  Future<void> saveStatus(Cargo cargo) => _write(
    '${cargo.trackCode} → ${cargo.status.label}',
    (_) => _doc(cargo.trackCode).update({
      'status': cargo.status.name,
      'history.${cargo.status.name}': FieldValue.serverTimestamp(),
    }),
  );

  DocumentReference<Map<String, dynamic>> _doc(String trackCode) =>
      _db.collection('cargos').doc(trackCode);

  Map<String, Object?> _newCargo(String uid, Cargo cargo) => {
    'ownerUid': uid,
    'trackCode': cargo.trackCode,
    'description': cargo.description,
    'status': cargo.status.name,
    'createdAt': Timestamp.fromDate(cargo.createdAt),
    'history': {cargo.status.name: Timestamp.fromDate(cargo.createdAt)},
  };

  Future<void> _write(String label, Future<void> Function(String uid) action) =>
      _safely(label, () async {
        await _session;
        final uid = _auth.currentUser?.uid;
        if (uid == null) throw StateError('үүлэнд нэвтрээгүй');
        await action(uid);
      });

  Future<void> _safely(String label, Future<void> Function() action) async {
    try {
      await action();
      debugPrint('Үүл OK: $label');
    } catch (e) {
      debugPrint('Үүлний алдаа ($label): $e');
    }
  }
}
