import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';

class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  bool _granted = false;
  bool _busy = false;
  String _statusText = 'Grant Bluetooth & Location permissions for Nearby P2P.';

  Future<void> _requestPermissions() async {
    setState(() => _busy = true);
    final statuses = await [
      Permission.location,
      Permission.bluetoothScan,
      Permission.bluetoothConnect,
      Permission.bluetoothAdvertise,
      Permission.nearbyWifiDevices,
    ].request();

    final allGranted = statuses.values.every(
      (status) => status.isGranted || status.isLimited,
    );

    setState(() {
      _busy = false;
      _granted = allGranted;
      _statusText = allGranted
          ? 'Permissions granted. You can start or join a nearby mesh.'
          : 'Some permissions were denied. Nearby P2P requires them.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = context.read<AuthProvider>().user?.name ?? 'Student';
    final chat = context.read<ChatProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Offline Nearby P2P')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _statusText,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _requestPermissions,
              icon: const Icon(Icons.security),
              label: const Text('Grant Nearby Permissions'),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _granted ? () => chat.startNearbyHost(name) : null,
              icon: const Icon(Icons.wifi_tethering),
              label: const Text('Host Nearby Mesh'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _granted ? () => chat.joinNearbyMesh(name) : null,
              icon: const Icon(Icons.radar),
              label: const Text('Join Nearby Mesh'),
            ),
          ],
        ),
      ),
    );
  }
}
