import 'package:flutter/material.dart';
import '../models/note_item.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class VaultScreen extends StatefulWidget {
  final StorageService storage;
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const VaultScreen({
    super.key,
    required this.storage,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late final TextEditingController _nameController =
      TextEditingController(text: widget.storage.savedUserName ?? '');
  final TextEditingController _noteController = TextEditingController();

  late String _userName = widget.storage.userName;
  late final List<NoteItem> _notes = widget.storage.loadNotes();

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  String _formatNow() {
    final d = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}.${two(d.month)}.${d.year}  ${two(d.hour)}:${two(d.minute)}';
  }

  Future<void> _saveName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      _showMessage('Please enter a name first');
      return;
    }
    await widget.storage.setUserName(name);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _userName = name);
    _showMessage('Name saved');
  }

  Future<void> _addNote() async {
    final title = _noteController.text.trim();
    if (title.isEmpty) return;

    final note = NoteItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      dateText: _formatNow(),
    );

    setState(() => _notes.insert(0, note));
    _noteController.clear();
    await widget.storage.saveNotes(_notes);
  }

  Future<void> _toggleNote(String id, bool value) async {
    final index = _notes.indexWhere((n) => n.id == id);
    if (index == -1) return;
    setState(() => _notes[index] = _notes[index].copyWith(isCompleted: value));
    await widget.storage.saveNotes(_notes);
  }

  Future<void> _deleteNote(String id) async {
    setState(() => _notes.removeWhere((n) => n.id == id));
    await widget.storage.saveNotes(_notes);
  }

  Widget _buildHeader() {
    final initial = _userName.isEmpty ? '?' : _userName[0].toUpperCase();
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.burgundy, Color(0xFFC0392B)],
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white24,
            child: Text(
              initial,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  _userName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: SwitchListTile(
        value: widget.isDark,
        onChanged: widget.onThemeChanged,
        secondary: Icon(widget.isDark ? Icons.dark_mode : Icons.light_mode),
        title: const Text('Dark mode',
            style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: const Text('Saved on this device'),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Profile',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveName(),
              decoration: const InputDecoration(
                labelText: 'Username',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saveName,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddNoteRow() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _noteController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addNote(),
              decoration: const InputDecoration(
                labelText: 'New note',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            tooltip: 'Add note',
            onPressed: _addNote,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteTile(NoteItem note) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: note.isCompleted,
          onChanged: (value) => _toggleNote(note.id, value ?? false),
        ),
        title: Text(
          note.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: note.isCompleted ? TextDecoration.lineThrough : null,
            color: note.isCompleted
                ? scheme.onSurface.withValues(alpha: 0.5)
                : scheme.onSurface,
          ),
        ),
        subtitle: Text(note.dateText),
        trailing: IconButton(
          tooltip: 'Delete note',
          icon: Icon(Icons.delete_outline, color: scheme.error),
          onPressed: () => _deleteNote(note.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notes Vault')),
      body: SafeArea(
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildThemeCard(),
            _buildProfileCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 10),
              child: Text(
                'My Notes (${_notes.length})',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700),
              ),
            ),
            _buildAddNoteRow(),
            if (_notes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: Text(
                    'No notes yet.\nAdd your first note above.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                      height: 1.4,
                    ),
                  ),
                ),
              )
            else
              ..._notes.map(_buildNoteTile),
          ],
        ),
      ),
    );
  }
}
