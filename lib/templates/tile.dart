import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:copypasta/models/pasta_item.dart';
import 'package:copypasta/templates/theme.dart';

/// One row in the list.
///
/// Copy is a button of its own rather than something buried in a detail
/// screen: getting text onto the clipboard is what the app is for.
class Tile extends StatelessWidget {
  final PastaItem item;
  final VoidCallback onTap;
  final VoidCallback onCopy;
  final VoidCallback onLongPress;

  const Tile({
    super.key,
    required this.item,
    required this.onTap,
    required this.onCopy,
    required this.onLongPress,
  });

  static final _dateFormat = DateFormat('d MMM y, h:mm a');

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final checklist = item.checklist;
    final done = checklist.where((e) => e.done).length;
    // A checklist previews its progress and the next open entries, a snippet
    // its first lines in monospace, everything else its text.
    final preview = item.isChecklist
        ? [
            '$done of ${checklist.length} done',
            ...checklist
                .where((e) => !e.done)
                .take(2)
                .map((e) => '\u2610 ${e.text}'),
          ].join('\n')
        : item.body.trim();
    final icon = switch (item.kind) {
      PastaKind.link => Icons.link_rounded,
      PastaKind.checklist => Icons.checklist_rounded,
      PastaKind.snippet => Icons.code_rounded,
      _ => Icons.notes_rounded,
    };

    // One surface per row. The kind icon sits on the row's own fill, the
    // metadata line is muted and small, and copy is a quiet icon on the right.
    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(Radii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, 14, Space.xs, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 34,
                margin: const EdgeInsets.only(right: Space.md + 2),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(Radii.sm + 2),
                ),
                child: Icon(icon, size: 18, color: scheme.primary),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title.isEmpty ? 'Untitled' : item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleMedium?.copyWith(
                        color: item.isLink ? scheme.primary : scheme.onSurface,
                      ),
                    ),
                    if (preview.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        preview,
                        maxLines: item.isChecklist ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: item.isSnippet
                            ? AppTheme.mono(
                                context,
                                size: 12.5,
                                color: scheme.onSurfaceVariant,
                              )
                            : text.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                      ),
                    ],
                    const SizedBox(height: Space.sm),
                    Row(
                      children: [
                        if (item.hasAttachments) ...[
                          Icon(
                            Icons.attach_file_rounded,
                            size: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 2),
                          Text(
                            '${item.attachments.length} \u00b7 ',
                            style: text.labelSmall,
                          ),
                        ],
                        Flexible(
                          child: Text(
                            '${item.kindLabel.toUpperCase()} \u00b7 '
                            '${_dateFormat.format(item.createdAt.toLocal())}',
                            overflow: TextOverflow.ellipsis,
                            style: text.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Copy',
                onPressed: onCopy,
                icon: const Icon(Icons.copy_rounded, size: 19),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
