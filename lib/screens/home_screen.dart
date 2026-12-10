import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';
import '../widgets/connection_banner.dart';
import '../widgets/group_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();
    final firstName = (auth.user?.name ?? 'Student').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'StudyMesh',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Nearby P2P',
            icon: const Icon(Icons.wifi_tethering),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.permissions);
            },
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
              }
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ConnectionBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hi, $firstName',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () {
                          groupProvider.clearError();
                          Navigator.of(context).pushNamed(AppRoutes.createGroup);
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('New Group'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          groupProvider.clearError();
                          Navigator.of(context).pushNamed(AppRoutes.joinGroup);
                        },
                        icon: const Icon(Icons.group_add_outlined),
                        label: const Text('Join Code'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, groupProvider)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, GroupProvider groupProvider) {
    final colorScheme = Theme.of(context).colorScheme;

    if (groupProvider.isLoading && groupProvider.groups.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (groupProvider.errorMessage != null && groupProvider.groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            groupProvider.errorMessage!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    if (groupProvider.groups.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: colorScheme.primaryContainer,
                child: Icon(
                  Icons.groups_outlined,
                  size: 36,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No study groups yet',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Create a new group or join one with a 6-character invite code.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: groupProvider.groups.length,
      itemBuilder: (context, index) {
        final group = groupProvider.groups[index];
        return GroupTile(
          group: group,
          onTap: () => Navigator.of(context).pushNamed(
            AppRoutes.chat,
            arguments: group,
          ),
          onInfoTap: () => Navigator.of(context).pushNamed(
            AppRoutes.groupInfo,
            arguments: group,
          ),
        );
      },
    );
  }
}
