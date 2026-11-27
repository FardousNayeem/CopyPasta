import 'package:flutter/material.dart';

import 'package:copypasta/models/pasta_item.dart';
import 'package:copypasta/templates/theme.dart';

/// Editable checklist: tick, rename, remove and add rows. Enter on a row adds
/// the next one, so a list can be typed in one go.
class ChecklistEditor extends StatefulWidget {
  final List<ChecklistEntry> initial;
  final ValueChanged<List<ChecklistEntry>> onChanged;

  const ChecklistEditor({
    super.key,
    required this.initial,
    required this.onChanged,
  });

  @override
  State<ChecklistEditor> createState() => _ChecklistEditorState();
}

class _Row {
  final TextEditingController controller;
  final FocusNode focus = FocusNode();
  bool done;

  _Row(String text, this.done) : controller = TextEditingController(text: text);

  void dispose() {
    controller.dispose();
    focus.dispose();
  }
}

class _ChecklistEditorState extends State<ChecklistEditor> {
  late final List<_Row> _rows = [
    for (final entry in widget.initial) _Row(entry.text, entry.done),
    if (widget.initial.isEmpty) _Row('', false),
  ];

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _emit() => widget.onChanged([
    for (final row in _rows)
      ChecklistEntry(row.controller.text, done: row.done),
  ]);

  void _addAfter(int index) {
    final row = _Row('', false);
    setState(() => _rows.insert(index + 1, row));
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => row.focus.requestFocus(),
    );
    _emit();
  }

  void _remove(int index) {
    setState(() => _rows.removeAt(index).dispose());
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _rows.length; i++)
          // Rows are separated by a hairline, not boxed, so the list reads as
          // one list instead of a stack of fields.
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Row(
              children: [
                Checkbox(
                  value: _rows[i].done,
                  onChanged: (value) {
                    setState(() => _rows[i].done = value ?? false);
                    _emit();
                  },
                ),
                Expanded(
                  child: TextField(
                    controller: _rows[i].controller,
                    focusNode: _rows[i].focus,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'List item',
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: Space.md),
                    ),
                    onChanged: (_) => _emit(),
                    onSubmitted: (_) => _addAfter(i),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: () => _remove(i),
                  icon: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: Space.sm),
        TextButton.icon(
          onPressed: () => _addAfter(_rows.length - 1),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Add item'),
        ),
      ],
    );
  }
}

/// Read-only checklist with live ticking and a progress line.
class ChecklistView extends StatelessWidget {
  final List<ChecklistEntry> entries;
  final ValueChanged<int> onToggle;

  const ChecklistView({
    super.key,
    required this.entries,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final done = entries.where((e) => e.done).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$done of ${entries.length} done',
                style: text.labelMedium,
              ),
            ),
            if (entries.isNotEmpty)
              Text(
                '${(done * 100 / entries.length).round()}%',
                style: AppTheme.mono(
                  context,
                  size: 12,
                  color: scheme.primary,
                  weight: 600,
                ),
              ),
          ],
        ),
        const SizedBox(height: Space.sm),
        TweenAnimationBuilder<double>(
          tween: Tween(end: entries.isEmpty ? 0 : done / entries.length),
          duration: AppTheme.quick * 2,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) => LinearProgressIndicator(value: value),
        ),
        const SizedBox(height: Space.md),
        for (var i = 0; i < entries.length; i++)
          CheckboxListTile(
            value: entries[i].done,
            onChanged: (_) => onToggle(i),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              entries[i].text,
              style: text.bodyLarge?.copyWith(
                decoration: entries[i].done ? TextDecoration.lineThrough : null,
                color: entries[i].done
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
              ),
            ),
          ),
      ],
    );
  }
}
