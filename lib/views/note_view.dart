import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import 'package:copypasta/models/attachment.dart';
import 'package:copypasta/models/pasta_item.dart';
import 'package:copypasta/services/attachment_store.dart';
import 'package:copypasta/services/file_intake.dart';
import 'package:copypasta/services/item_store.dart';
import 'package:copypasta/templates/attachment_row.dart';
import 'package:copypasta/templates/checklist.dart';
import 'package:copypasta/templates/theme.dart';

/// Reads the item by id out of the store rather than taking a copy.
///
/// The old screen was handed a decoded map and a list index. If a sync or a
/// delete landed while it was open, the index pointed at the wrong row and the
/// save wrote over a different note.
class NoteView extends StatefulWidget {
  final String itemId;
  const NoteView({super.key, required this.itemId});

  @override
  State<NoteView> createState() => _NoteViewState();
}

class _NoteViewState extends State<NoteView> {
  final _store = ItemStore.instance;

  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;

  bool _editing = false;
  bool _picking = false;
  String? _openingId;

  /// Attachments as they stand in the editor. Kept separate from the stored
  /// item so a removal can be undone by leaving edit mode without saving.
  late List<Attachment> _draftAttachments;

  /// Checklist rows as they stand in the editor.
  List<ChecklistEntry> _draftEntries = const [];

  static final _dateFormat = DateFormat('d MMM y, h:mm a');

  PastaItem? get _item {
    for (final item in _store.allItems) {
      if (item.id == widget.itemId && !item.deleted) return item;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final item = _item;
    _titleController = TextEditingController(text: item?.title ?? '');
    _bodyController = TextEditingController(text: item?.body ?? '');
    _draftAttachments = List.of(item?.attachments ?? const []);
    _draftEntries = item?.checklist ?? const [];
  }

  /// Ticking an entry saves at once: it is the whole point of a checklist, and
  /// it syncs like any other edit.
  Future<void> _toggle(PastaItem item, int index) async {
    final entries = List.of(item.checklist);
    entries[index] = entries[index].toggled();
    await _store.update(item.copyWith(body: ChecklistEntry.serialize(entries)));
  }

  bool _isAvailable(Attachment attachment) =>
      AttachmentStore.instance.isReady &&
      AttachmentStore.instance.has(attachment.id);

  Future<void> _openAttachment(Attachment attachment) async {
    setState(() => _openingId = attachment.id);
    final problem = await openAttachment(attachment);
    if (!mounted) return;
    setState(() => _openingId = null);
    if (problem != null) _toast(problem);
  }

  Future<void> _attachFiles() async {
    setState(() => _picking = true);
    final outcome = await pickAndImportFiles();
    if (!mounted) return;
    setState(() {
      _picking = false;
      _draftAttachments.addAll(outcome.imported);
    });
    final message = outcome.message;
    if (message != null) _toast(message);
  }

  void _removeAttachment(Attachment attachment) {
    // The bytes stay on disk until the edit is saved. The store's garbage
    // collection removes them once nothing points at them any more.
    setState(() => _draftAttachments.remove(attachment));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    final item = _item;
    if (item == null) {
      _toast('This note no longer exists');
      return;
    }
    final body = item.isChecklist
        ? ChecklistEntry.serialize(_draftEntries)
        : _bodyController.text;
    if (_titleController.text.trim().isEmpty &&
        body.trim().isEmpty &&
        _draftAttachments.isEmpty) {
      _toast('It needs a title, some text or a file');
      return;
    }
    await _store.update(
      item.copyWith(
        title: _titleController.text.trim(),
        body: body,
        attachments: List.of(_draftAttachments),
      ),
    );
    if (!mounted) return;
    setState(() => _editing = false);
    _toast('Saved');
  }

  Future<void> _copy() async {
    final item = _item;
    if (item == null) return;
    await Clipboard.setData(ClipboardData(text: item.copyPayload));
    if (!mounted) return;
    _toast('Copied to clipboard');
  }

  Future<void> _delete() async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete note'),
        content: const Text(
          'It will be removed from this device and from any device you sync '
          'with next.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _store.delete(widget.itemId);
    if (!mounted) return;
    Navigator.pop(context);
  }

  /// In read mode a field draws no box at all, so a note reads as a page of
  /// text. The filled field only appears once the user asks to edit.
  InputDecoration _fieldDecoration(String hint) => _editing
      ? InputDecoration(hintText: hint)
      : const InputDecoration(
          filled: false,
          border: InputBorder.none,
          disabledBorder: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ).copyWith(hintText: hint);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final item = _item;

        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Note')),
            body: Center(
              child: EmptyState(
                icon: Icons.delete_outline_rounded,
                title: 'This note is gone',
                message: 'It was deleted here or on a device you synced with.',
                action: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to list'),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(_editing ? 'Editing' : item.kindLabel),
            actions: [
              IconButton(
                tooltip: 'Copy',
                onPressed: _copy,
                icon: const Icon(Icons.copy_rounded),
              ),
              IconButton(
                tooltip: _editing ? 'Save' : 'Edit',
                onPressed: () {
                  if (_editing) {
                    _save();
                  } else {
                    setState(() {
                      _draftAttachments = List.of(item.attachments);
                      _draftEntries = item.checklist;
                      _bodyController.text = item.body;
                      _editing = true;
                    });
                  }
                },
                icon: Icon(_editing ? Icons.check_rounded : Icons.edit_rounded),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
              Space.gutter,
              Space.sm,
              Space.gutter,
              Space.xxl + 8,
            ),
            children: [
              TextField(
                controller: _titleController,
                // Read only, not disabled: a disabled field fades its text,
                // and read mode should still let you select a word.
                readOnly: !_editing,
                showCursor: _editing,
                maxLines: null,
                style: text.headlineSmall,
                decoration: _fieldDecoration('Title'),
              ),
              const SizedBox(height: Space.sm),
              Text(
                'Saved ${_dateFormat.format(item.createdAt.toLocal())}'
                '${item.updatedAt.difference(item.createdAt).inMinutes > 1 ? '  edited ${_dateFormat.format(item.updatedAt.toLocal())}' : ''}',
                style: text.labelSmall,
              ),
              const SizedBox(height: Space.xl),
              if (item.isChecklist && _editing)
                ChecklistEditor(
                  key: ValueKey('edit-${item.id}'),
                  initial: _draftEntries,
                  onChanged: (entries) => _draftEntries = entries,
                )
              else if (item.isChecklist)
                ChecklistView(
                  entries: item.checklist,
                  onToggle: (index) => _toggle(item, index),
                )
              else
                // A snippet keeps a code block surface in read mode so the
                // monospace text has an edge to sit against.
                Container(
                  padding: item.isSnippet && !_editing
                      ? const EdgeInsets.all(Space.lg)
                      : EdgeInsets.zero,
                  decoration: item.isSnippet && !_editing
                      ? BoxDecoration(
                          color: scheme.surfaceContainerLow,
                          borderRadius: AppTheme.borderRadius,
                        )
                      : null,
                  child: TextField(
                    controller: _bodyController,
                    readOnly: !_editing,
                    showCursor: _editing,
                    minLines: _editing ? 8 : 1,
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: item.isSnippet
                        ? TextCapitalization.none
                        : TextCapitalization.sentences,
                    autocorrect: !item.isSnippet,
                    style: item.isSnippet
                        ? AppTheme.mono(
                            context,
                            size: 13.5,
                            color: scheme.onSurface,
                          )
                        : text.bodyLarge,
                    decoration: _fieldDecoration(
                      item.isSnippet ? 'Code' : 'Text',
                    ),
                  ),
                ),
              const SizedBox(height: Space.xxl),
              if ((!item.isChecklist && !item.isSnippet) || item.hasAttachments)
                AttachmentSection(
                  attachments: _editing ? _draftAttachments : item.attachments,
                  isAvailable: _isAvailable,
                  busyAttachmentId: _openingId,
                  onOpen: _editing ? null : _openAttachment,
                  onRemove: _editing ? _removeAttachment : null,
                  action: _editing
                      ? TextButton.icon(
                          onPressed: _picking ? null : _attachFiles,
                          icon: _picking
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.attach_file_rounded, size: 18),
                          label: Text(_picking ? 'Adding' : 'Attach'),
                        )
                      : null,
                ),
            ],
          ),
        );
      },
    );
  }
}
