import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/message.dart';
import 'message_transport.dart';

class FirebaseTransport implements MessageTransport {
  final FirebaseFirestore _firestore;

  FirebaseTransport({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _messagesRef(String groupId) {
    return _firestore.collection('groups').doc(groupId).collection('messages');
  }

  @override
  Future<void> send(Message message) async {
    // Use clientId as the Firestore document ID so retries are idempotent.
    final payload = message.copyWith(
      id: message.clientId,
      status: MessageStatus.sent,
    );
    await _messagesRef(message.groupId)
        .doc(message.clientId)
        .set(payload.toMap());
  }

  @override
  Stream<List<Message>> watchMessages(String groupId) {
    return _messagesRef(groupId)
        .orderBy('sentAt', descending: false)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Message.fromMap(
                  doc.data(),
                  docId: doc.id,
                ).copyWith(status: MessageStatus.sent),
              )
              .toList(),
        );
  }

  @override
  Future<void> dispose() async {}
}
