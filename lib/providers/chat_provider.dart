import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/message_cache.dart';
import '../models/message.dart';
import '../services/connectivity_service.dart';
import '../services/transport/firebase_transport.dart';
import '../services/transport/message_transport.dart';
import '../services/transport/nearby_transport.dart';

class ChatProvider extends ChangeNotifier {
  final MessageTransport _transport;
  final NearbyTransport _nearbyTransport;
  final MessageCache _cache;
  final ConnectivityService _connectivity;
  final Uuid _uuid = const Uuid();

  final Map<String, List<Message>> _messagesByGroup = {};
  final Map<String, StreamSubscription<List<Message>>> _subscriptions = {};
  final Map<String, StreamSubscription<List<Message>>> _nearbySubscriptions = {};
  String? _activeGroupId;
  bool _isOnline = true;
  bool _isRetrying = false;
  StreamSubscription<bool>? _connectivitySub;

  ChatProvider({
    MessageTransport? transport,
    NearbyTransport? nearbyTransport,
    MessageCache? cache,
    ConnectivityService? connectivity,
  })  : _transport = transport ?? FirebaseTransport(),
        _nearbyTransport = nearbyTransport ?? NearbyTransport(),
        _cache = cache ?? MessageCache(),
        _connectivity = connectivity ?? ConnectivityService() {
    _initConnectivity();
  }

  Future<void> startNearbyHost(String displayName) =>
      _nearbyTransport.startHost(displayName);

  Future<void> joinNearbyMesh(String displayName) =>
      _nearbyTransport.startDiscovery(displayName);

  bool get isOnline => _isOnline;

  Future<void> _initConnectivity() async {
    _isOnline = await _connectivity.checkOnline();
    notifyListeners();

    _connectivitySub = _connectivity.onStatusChange.listen((online) async {
      final wasOffline = !_isOnline;
      _isOnline = online;
      notifyListeners();

      if (online && wasOffline) {
        await retryAllPendingAndFailed();
      }
    });
  }

  List<Message> messagesFor(String groupId) =>
      _messagesByGroup[groupId] ?? const [];

  Future<void> openGroup(String groupId) async {
    _activeGroupId = groupId;

    // 1. Load cached messages immediately so offline views work right away.
    final cached = await _cache.getMessages(groupId);
    _messagesByGroup[groupId] = _dedupeAndSort(cached);
    notifyListeners();

    // 2. Subscribe to online (Firebase) and offline (Nearby P2P) streams;
    // _mergeIncoming deduplicates by clientId so dual-delivered messages show once.
    _subscriptions[groupId]?.cancel();
    _subscriptions[groupId] = _transport.watchMessages(groupId).listen(
      (incoming) async {
        await _mergeIncoming(groupId, incoming);
      },
      onError: (_) {},
    );

    _nearbySubscriptions[groupId]?.cancel();
    _nearbySubscriptions[groupId] =
        _nearbyTransport.watchMessages(groupId).listen(
      (incoming) async {
        await _mergeIncoming(groupId, incoming);
      },
      onError: (_) {},
    );
  }

  void closeGroup(String groupId) {
    if (_activeGroupId == groupId) {
      _activeGroupId = null;
    }
    _subscriptions.remove(groupId)?.cancel();
    _nearbySubscriptions.remove(groupId)?.cancel();
  }

  Future<void> sendMessage({
    required String groupId,
    required String senderId,
    required String senderName,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final clientId = _uuid.v4();
    final pendingMessage = Message(
      id: clientId,
      clientId: clientId,
      groupId: groupId,
      senderId: senderId,
      senderName: senderName,
      text: trimmed,
      sentAt: DateTime.now(),
      status: MessageStatus.pending,
    );

    // Save locally as pending before attempting network delivery.
    final current = List<Message>.from(messagesFor(groupId))
      ..add(pendingMessage);
    _messagesByGroup[groupId] = _dedupeAndSort(current);
    await _cache.saveMessages(groupId, _messagesByGroup[groupId]!);
    notifyListeners();

    await _deliverMessage(pendingMessage);
  }

  Future<void> _deliverMessage(Message message) async {
    var delivered = false;

    if (_nearbyTransport.isConnected) {
      try {
        await _nearbyTransport.send(message);
        delivered = true;
      } catch (_) {}
    }

    try {
      await _transport.send(message);
      delivered = true;
    } catch (_) {}

    await _updateMessageStatus(
      message.groupId,
      message.clientId,
      delivered ? MessageStatus.sent : MessageStatus.failed,
    );
  }

  Future<void> retryMessage(Message message) async {
    await _updateMessageStatus(
      message.groupId,
      message.clientId,
      MessageStatus.pending,
    );
    await _deliverMessage(message.copyWith(status: MessageStatus.pending));
  }

  Future<void> retryAllPendingAndFailed() async {
    if (_isRetrying) return;
    _isRetrying = true;
    try {
      final queued = await _cache.getPendingOrFailedMessages();
      for (final msg in queued) {
        await retryMessage(msg);
      }
    } finally {
      _isRetrying = false;
    }
  }

  Future<void> _mergeIncoming(String groupId, List<Message> incoming) async {
    final existing = messagesFor(groupId);
    final merged = _dedupeAndSort([...existing, ...incoming]);
    _messagesByGroup[groupId] = merged;
    await _cache.saveMessages(groupId, merged);
    notifyListeners();
  }

  Future<void> _updateMessageStatus(
    String groupId,
    String clientId,
    MessageStatus status,
  ) async {
    final list = List<Message>.from(
      _messagesByGroup[groupId] ?? await _cache.getMessages(groupId),
    );
    final index = list.indexWhere((m) => m.clientId == clientId);
    if (index == -1) return;

    list[index] = list[index].copyWith(status: status);
    _messagesByGroup[groupId] = _dedupeAndSort(list);
    await _cache.saveMessages(groupId, _messagesByGroup[groupId]!);
    notifyListeners();
  }

  List<Message> _dedupeAndSort(List<Message> items) {
    final byClientId = <String, Message>{};
    for (final msg in items) {
      final existing = byClientId[msg.clientId];
      if (existing == null || msg.status == MessageStatus.sent) {
        byClientId[msg.clientId] = msg;
      }
    }
    final result = byClientId.values.toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    return result;
  }

  @override
  void dispose() {
    _connectivitySub?.cancel();
    for (final sub in _subscriptions.values) {
      sub.cancel();
    }
    for (final sub in _nearbySubscriptions.values) {
      sub.cancel();
    }
    _transport.dispose();
    _nearbyTransport.dispose();
    super.dispose();
  }
}
