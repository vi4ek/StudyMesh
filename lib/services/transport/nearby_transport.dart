import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:nearby_connections/nearby_connections.dart';

import '../../models/message.dart';
import 'message_transport.dart';

class NearbyTransport implements MessageTransport {
  static const String _serviceId = 'com.studymesh.p2p';
  final Strategy _strategy = Strategy.P2P_STAR;
  final Nearby _nearby = Nearby();

  final Map<String, List<Message>> _groupMessages = {};
  final Map<String, StreamController<List<Message>>> _controllers = {};
  final Set<String> _connectedEndpoints = {};
  bool _isHost = false;

  bool get isConnected => _connectedEndpoints.isNotEmpty;
  int get peerCount => _connectedEndpoints.length;

  Future<void> startHost(String displayName) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _isHost = true;

    await _nearby.startAdvertising(
      displayName,
      _strategy,
      serviceId: _serviceId,
      onConnectionInitiated: (endpointId, info) {
        _acceptConnection(endpointId);
      },
      onConnectionResult: (endpointId, status) {
        if (status == Status.CONNECTED) {
          _connectedEndpoints.add(endpointId);
        }
      },
      onDisconnected: (endpointId) {
        _connectedEndpoints.remove(endpointId);
      },
    );
  }

  Future<void> startDiscovery(String displayName) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    _isHost = false;

    await _nearby.startDiscovery(
      displayName,
      _strategy,
      serviceId: _serviceId,
      onEndpointFound: (endpointId, endpointName, serviceId) {
        _nearby.requestConnection(
          displayName,
          endpointId,
          onConnectionInitiated: (id, info) {
            _acceptConnection(id);
          },
          onConnectionResult: (id, status) {
            if (status == Status.CONNECTED) {
              _connectedEndpoints.add(id);
            }
          },
          onDisconnected: (id) {
            _connectedEndpoints.remove(id);
          },
        );
      },
      onEndpointLost: (_) {},
    );
  }

  void _acceptConnection(String endpointId) {
    _nearby.acceptConnection(
      endpointId,
      onPayLoadRecieved: (id, payload) {
        if (payload.type != PayloadType.BYTES || payload.bytes == null) return;
        _handleIncomingBytes(id, payload.bytes!);
      },
    );
  }

  Future<void> _handleIncomingBytes(String fromEndpointId, Uint8List bytes) async {
    try {
      final decoded = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      final message = Message.fromMap(decoded).copyWith(
        status: MessageStatus.sent,
      );

      _recordMessage(message);

      // Host relays incoming messages to all other connected peers.
      if (_isHost) {
        for (final endpointId in _connectedEndpoints) {
          if (endpointId != fromEndpointId) {
            await _nearby.sendBytesPayload(endpointId, bytes);
          }
        }
      }
    } catch (_) {
      // Ignore malformed P2P payloads.
    }
  }

  void _recordMessage(Message message) {
    final list = _groupMessages.putIfAbsent(message.groupId, () => []);
    final exists = list.any((m) => m.clientId == message.clientId);
    if (!exists) {
      list.add(message);
      _controllers[message.groupId]?.add(List<Message>.unmodifiable(list));
    }
  }

  @override
  Future<void> send(Message message) async {
    if (_connectedEndpoints.isEmpty) {
      throw StateError('No nearby peers connected.');
    }
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(message.toMap())));
    for (final endpointId in _connectedEndpoints) {
      await _nearby.sendBytesPayload(endpointId, bytes);
    }
    _recordMessage(message.copyWith(status: MessageStatus.sent));
  }

  @override
  Stream<List<Message>> watchMessages(String groupId) {
    final controller = _controllers.putIfAbsent(
      groupId,
      () => StreamController<List<Message>>.broadcast(),
    );
    return controller.stream;
  }

  Future<void> stopAll() async {
    await _nearby.stopAdvertising();
    await _nearby.stopDiscovery();
    await _nearby.stopAllEndpoints();
    _connectedEndpoints.clear();
  }

  @override
  Future<void> dispose() async {
    await stopAll();
    for (final controller in _controllers.values) {
      await controller.close();
    }
  }
}
