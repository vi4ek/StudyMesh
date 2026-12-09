import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:studymesh/models/message.dart';
import 'package:studymesh/widgets/message_bubble.dart';

void main() {
  testWidgets('MessageBubble displays sender name and message text', (
    tester,
  ) async {
    final msg = Message(
      id: '1',
      clientId: 'client-1',
      groupId: 'group-1',
      senderId: 'user-2',
      senderName: 'Aarav',
      text: 'Notes uploaded for Chapter 3',
      sentAt: DateTime(2026, 12, 9, 10, 30),
      status: MessageStatus.sent,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MessageBubble(
            message: msg,
            isMe: false,
          ),
        ),
      ),
    );

    expect(find.text('Aarav'), findsOneWidget);
    expect(find.text('Notes uploaded for Chapter 3'), findsOneWidget);
  });
}
