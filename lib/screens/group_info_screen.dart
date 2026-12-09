import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/routes.dart';
import '../models/app_user.dart';
import '../models/group.dart';
import '../providers/auth_provider.dart';
import '../providers/group_provider.dart';

class GroupInfoScreen extends StatefulWidget {
  final Group group;

  const GroupInfoScreen({super.key, required this.group});

  @override
  State<GroupInfoScreen> createState() => _GroupInfoScreenState();
}

class _GroupInfoScreenState extends State<GroupInfoScreen> {
  late Future<List<AppUser>> _membersFuture;

  @override
  void initState() {
    super.initState();
    _membersFuture =
        context.read<GroupProvider>().fetchMembers(widget.group.memberIds);
  }

  Future<void> _leaveGroup() async {
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;

    final left = await context.read<GroupProvider>().leaveGroup(
          groupId: widget.group.id,
          uid: uid,
        );

    if (left && mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;

    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (group.description.isNotEmpty) ...[
            Text(
              group.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
          ],
          Card(
            child: ListTile(
              title: const Text('Invite Code'),
              subtitle: Text(
                group.inviteCode,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      letterSpacing: 3,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              trailing: IconButton(
                tooltip: 'Copy invite code',
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: group.inviteCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invite code copied.')),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Members (${group.memberIds.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FutureBuilder<List<AppUser>>(
            future: _membersFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return const Text('Unable to load member details.');
              }

              final members = snapshot.data ?? const <AppUser>[];
              return Column(
                children: members
                    .map(
                      (member) => ListTile(
                        leading: const CircleAvatar(child: Icon(Icons.person)),
                        title: Text(member.name),
                        subtitle:
                            member.email.isNotEmpty ? Text(member.email) : null,
                      ),
                    )
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _leaveGroup,
            icon: const Icon(Icons.exit_to_app),
            label: const Text('Leave Group'),
          ),
        ],
      ),
    );
  }
}
