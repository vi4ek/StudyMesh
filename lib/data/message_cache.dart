import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/message.dart';

class MessageCache {
  static const String _boxName = 'messages_cache';

  Future<Box<String>> _openBox() async {
    if (Hive.isBoxOpen(_boxName)) {
      return Hive.box<String>(_boxName);
    }
    return Hive.openBox<String>(_boxName);
  }

  Future<List<Message>> getMessages(String groupId) async {
    final box = await _openBox();
    final raw = box.get(groupId);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw) as List<dynamic>;
    final messages = decoded
        .map((item) => Message.fromMap(Map<String, dynamic>.from(item as Map)))
        .toList();
    messages.sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return messages;
  }

  Future<void> saveMessages(String groupId, List<Message> messages) async {
    final box = await _openBox();
    final encoded = jsonEncode(messages.map((m) => m.toMap()).toList());
    await box.put(groupId, encoded);
  }

  Future<List<Message>> getPendingOrFailedMessages() async {
    final box = await _openBox();
    final result = <Message>[];

    for (final key in box.keys) {
      final raw = box.get(key);
      if (raw == null || raw.isEmpty) continue;
      final decoded = jsonDecode(raw) as List<dynamic>;
      for (final item in decoded) {
        final msg = Message.fromMap(Map<String, dynamic>.from(item as Map));
        if (msg.status == MessageStatus.pending ||
            msg.status == MessageStatus.failed) {
          result.add(msg);
        }
      }
    }

    result.sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return result;
  }
}
