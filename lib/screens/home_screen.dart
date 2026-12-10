import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/routes.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/group_provider.dart';
import '../widgets/connection_banner.dart';
import '../widgets/group_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final groupProvider = context.watch<GroupProvider>();
    final isOnline = context.select<ChatProvider, bool>((c) => c.isOnline);
    final colorScheme = Theme.of(context).colorScheme;
    final firstName = (auth.user?.name ?? 'Student').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.hub_outlined, color: colorScheme.primary),
            const SizedBox(width: 8),
            const Text(
              'StudyMesh',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isOnline
                  ? colorScheme.secondaryContainer
                  : colorScheme.errorContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isOnline ? Icons.wifi : Icons.wifi_off,
                  size: 14,
                  color: isOnline
                      ? colorScheme.onSecondaryContainer
                      : colorScheme.onErrorContainer,
                ),
                const SizedBox(width: 4),
                Text(
                  isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isOnline
                        ? colorScheme.onSecondaryContainer
                        : colorScheme.onErrorContainer,
                  ),
                ),
              ],
            ),
          ),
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, $firstName',
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Create a study group or join with a 6-character invite code.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () {
                                    groupProvider.clearError();
                                    Navigator.of(context)
                                        .pushNamed(AppRoutes.createGroup);
                                  },
                                  icon: const Icon(Icons.add),
                                  label: const Text('Create Group'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    groupProvider.clearError();
                                    Navigator.of(context)
                                        .pushNamed(AppRoutes.joinGroup);
                                  },
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  icon: const Icon(Icons.group_add_outlined),
                                  label: const Text('Join Code'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() => _query = value.trim().toLowerCase());
                    },
                    decoration: InputDecoration(
                      hintText: 'Search your study groups...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                    ),
                  ),
                ),
                _buildGroupList(context, groupProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupList(BuildContext context, GroupProvider groupProvider) {
    final colorScheme = Theme.of(context).colorScheme;

    if (groupProvider.isLoading && groupProvider.groups.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (groupProvider.errorMessage != null && groupProvider.groups.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          groupProvider.errorMessage!,
          textAlign: TextAlign.center,
        ),
      );
    }

    final filtered = _query.isEmpty
        ? groupProvider.groups
        : groupProvider.groups
            .where((g) => g.name.toLowerCase().contains(_query))
            .toList();

    if (filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 34,
              backgroundColor: colorScheme.primaryContainer,
              child: Icon(
                Icons.groups_outlined,
                size: 34,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _query.isEmpty
                  ? 'No study groups yet'
                  : 'No groups matching "$_query"',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: filtered
          .map(
            (group) => GroupTile(
              group: group,
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.chat,
                arguments: group,
              ),
              onInfoTap: () => Navigator.of(context).pushNamed(
                AppRoutes.groupInfo,
                arguments: group,
              ),
            ),
          )
          .toList(),
    );
  }
}
