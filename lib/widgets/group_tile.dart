import 'package:flutter/material.dart';

import '../models/group.dart';

class GroupTile extends StatelessWidget {
  final Group group;
  final VoidCallback onTap;
  final VoidCallback? onInfoTap;

  const GroupTile({
    super.key,
    required this.group,
    required this.onTap,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Text(
            group.name.isNotEmpty ? group.name[0].toUpperCase() : 'G',
            style: TextStyle(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          group.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          group.description.isNotEmpty
              ? group.description
              : '${group.memberIds.length} member(s)',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: IconButton(
          tooltip: 'Group info',
          icon: const Icon(Icons.info_outline),
          onPressed: onInfoTap,
        ),
      ),
    );
  }
}
