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
    final groupProvider = context.watch<GroupProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyMesh'),
        actions: [
          IconButton(
            tooltip: 'Nearby P2P',
            icon: const Icon(Icons.wifi_tethering),
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.permissions);
            },
          ),
          IconButton(
            tooltip: 'Join with code',
            icon: const Icon(Icons.group_add_outlined),
            onPressed: () {
              groupProvider.clearError();
              Navigator.of(context).pushNamed(AppRoutes.joinGroup);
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
        children: [
          const ConnectionBanner(),
          Expanded(child: _buildBody(context, groupProvider)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          groupProvider.clearError();
          Navigator.of(context).pushNamed(AppRoutes.createGroup);
        },
        icon: const Icon(Icons.add),
        label: const Text('New Group'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, GroupProvider groupProvider) {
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
              Icon(
                Icons.groups_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 16),
              Text(
                'No study groups yet',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Create a new group or join one with a 6-character invite code.',
                textAlign: TextAlign.center,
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
