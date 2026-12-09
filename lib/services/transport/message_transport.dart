import '../../models/message.dart';

// Abstraction for message delivery so online (Firebase) and offline (Nearby P2P)
// transports can be swapped or combined without changing ChatProvider or UI.
abstract class MessageTransport {
  Future<void> send(Message message);

  Stream<List<Message>> watchMessages(String groupId);

  Future<void> dispose() async {}
}
