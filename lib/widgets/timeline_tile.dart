import 'package:flutter/material.dart';

import '../models/story_action.dart';
import '../theme/app_theme.dart';

class TimelineTile extends StatelessWidget {
  final int index;
  final StoryAction action;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;

  const TimelineTile({
    super.key,
    required this.index,
    required this.action,
    required this.isFirst,
    required this.isLast,
    required this.onTap,
    required this.onEdit,
    required this.onDuplicate,
    required this.onDelete,
    required this.onMoveUp,
    required this.onMoveDown,
  });

  @override
  Widget build(BuildContext context) {
    final others = action.others.isEmpty
        ? ''
        : ' مع ${action.others.join(' و ')}';
    return Card(
      color: AppColors.surface,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Text('${index + 1}',
              style: const TextStyle(color: Colors.white)),
        ),
        title: Text(
          '${action.character}$others: ${action.type.label}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${action.scene} • ${action.duration.round()} ثانية'
          '${action.text.isEmpty ? '' : '\n"${action.text}"'}',
        ),
        isThreeLine: action.text.isNotEmpty,
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'edit':
                onEdit();
                break;
              case 'duplicate':
                onDuplicate();
                break;
              case 'up':
                onMoveUp();
                break;
              case 'down':
                onMoveDown();
                break;
              case 'delete':
                onDelete();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('تعديل الحركة'),
              ),
            ),
            const PopupMenuItem(
              value: 'duplicate',
              child: ListTile(
                leading: Icon(Icons.copy),
                title: Text('تكرار الحركة'),
              ),
            ),
            PopupMenuItem(
              value: 'up',
              enabled: !isFirst,
              child: const ListTile(
                leading: Icon(Icons.arrow_upward),
                title: Text('حركها لفوق'),
              ),
            ),
            PopupMenuItem(
              value: 'down',
              enabled: !isLast,
              child: const ListTile(
                leading: Icon(Icons.arrow_downward),
                title: Text('حركها لتحت'),
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('حذف الحركة',
                    style: TextStyle(color: Colors.red)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
