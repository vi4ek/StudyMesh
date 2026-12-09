import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/group.dart';

class GroupService {
  final FirebaseFirestore _firestore;
  final Random _random = Random.secure();

  // Omit ambiguous characters (0/O, 1/I) for easier manual code entry.
  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  GroupService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Stream<List<Group>> watchMyGroups(String uid) {
    return _firestore
        .collection('groups')
        .where('memberIds', arrayContains: uid)
        .snapshots()
        .map((snapshot) {
      final groups = snapshot.docs
          .map((doc) => Group.fromMap(doc.id, doc.data()))
          .toList();
      groups.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return groups;
    });
  }

  Future<Group> createGroup({
    required String name,
    required String description,
    required String uid,
  }) async {
    final code = await _generateUniqueInviteCode();
    final groupRef = _firestore.collection('groups').doc();
    final codeRef = _firestore.collection('inviteCodes').doc(code);

    final group = Group(
      id: groupRef.id,
      name: name.trim(),
      description: description.trim(),
      inviteCode: code,
      createdBy: uid,
      memberIds: [uid],
      createdAt: DateTime.now(),
    );

    final batch = _firestore.batch();
    batch.set(groupRef, group.toMap());
    batch.set(codeRef, {
      'groupId': groupRef.id,
      'createdBy': uid,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await batch.commit();

    return group;
  }

  Future<String> joinByCode({
    required String code,
    required String uid,
  }) async {
    final normalized = code.trim().toUpperCase();
    final codeDoc =
        await _firestore.collection('inviteCodes').doc(normalized).get();

    final data = codeDoc.data();
    if (!codeDoc.exists || data == null || data['groupId'] == null) {
      throw StateError('Invalid invite code.');
    }

    final groupId = data['groupId'] as String;
    await _firestore.collection('groups').doc(groupId).update({
      'memberIds': FieldValue.arrayUnion([uid]),
    });

    return groupId;
  }

  Future<void> leaveGroup({
    required String groupId,
    required String uid,
  }) async {
    await _firestore.collection('groups').doc(groupId).update({
      'memberIds': FieldValue.arrayRemove([uid]),
    });
  }

  Future<List<AppUser>> fetchMembers(List<String> memberIds) async {
    if (memberIds.isEmpty) return const [];

    final futures = memberIds.map((uid) async {
      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();
      if (!doc.exists || data == null) {
        return AppUser(
          uid: uid,
          name: 'Unknown Member',
          email: '',
          createdAt: DateTime.now(),
        );
      }
      return AppUser.fromMap(data);
    });

    return Future.wait(futures);
  }

  Future<String> _generateUniqueInviteCode() async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = List.generate(
        6,
        (_) => _codeChars[_random.nextInt(_codeChars.length)],
      ).join();

      final existing =
          await _firestore.collection('inviteCodes').doc(code).get();
      if (!existing.exists) return code;
    }
    throw StateError('Could not generate a unique invite code.');
  }
}
