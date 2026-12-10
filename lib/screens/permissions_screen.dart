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
  String _statusText =
      'Grant Bluetooth & Location permissions to connect with nearby peers without internet.';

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
          ? 'Permissions granted. Ready to broadcast or scan nearby peers.'
          : 'Some permissions were denied. Nearby P2P requires them.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final name = context.read<AuthProvider>().user?.name ?? 'Student';
    final chat = context.read<ChatProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby P2P Mesh')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                children: [
                  Text(
                    _granted ? 'Mesh Radar Ready' : 'Mesh Radar Setup',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _statusText,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 24),
                  // Concentric radar rings inspired by the Stitch Mesh Radar view.
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 170,
                          height: 170,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.secondary.withValues(alpha: 0.25),
                            ),
                            color: colorScheme.secondaryContainer
                                .withValues(alpha: 0.18),
                          ),
                        ),
                        Container(
                          width: 118,
                          height: 118,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.secondary.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: _granted
                              ? colorScheme.secondary
                              : colorScheme.primary,
                          child: Icon(
                            Icons.wifi_tethering,
                            size: 32,
                            color: colorScheme.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _requestPermissions,
                      icon: const Icon(Icons.security),
                      label: const Text('Grant Nearby Permissions'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.tonalIcon(
                      onPressed: _granted
                          ? () {
                              chat.startNearbyHost(name);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Broadcasting Nearby P2P host...'),
                                ),
                              );
                            }
                          : null,
                      icon: const Icon(Icons.cell_tower),
                      label: const Text('Broadcast Presence (Host)'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _granted
                          ? () {
                              chat.joinNearbyMesh(name);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Scanning for nearby hosts...'),
                                ),
                              );
                            }
                          : null,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.radar),
                      label: const Text('Scan Nearby (Join)'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
