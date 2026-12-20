import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/auth_service.dart';
import '../services/library.dart';
import '../widgets/library_status.dart';
import '../widgets/pattern_card.dart';
import 'admin_page.dart';
import 'login_page.dart';
import 'row_tracker_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.samples, required this.library});

  final List<CrochetPattern> samples;
  final Library? library;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String? _email;

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    final email = await loadEmail();
    if (!mounted) return;
    setState(() {
      _email = email;
    });
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış yapılsın mı?'),
        content: const Text('Kaydettiğin modeller hesabında kalır.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Çıkış yap'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await logout();
    clearLibrary();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _header(ColorScheme colors) {
    final name = userName ?? '';
    // Dart 'i' harfini 'I' yapar; Türkçe karşılığı 'İ'.
    final initial = name.isEmpty
        ? '?'
        : name.characters.first.replaceAll('i', 'İ').toUpperCase();
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(32)),
      child: ColoredBox(
        color: colors.primary,
        child: SafeArea(
          top: false,
          bottom: false,
          minimum: const EdgeInsets.symmetric(horizontal: 16),
          child: Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 28),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: colors.onPrimary,
                  child: Text(
                    initial,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (_email != null)
                        Text(
                          _email!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.onPrimary),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, int value) {
    return Expanded(
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
          child: Column(
            children: [
              Text(
                '$value',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ongoingCard(CrochetPattern pattern, int done) {
    final total = pattern.rows.length;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox.square(
            dimension: 52,
            child: PatternPhoto(pattern: pattern),
          ),
        ),
        title: Text(
          pattern.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$done / $total sıra'),
            const SizedBox(height: 6),
            LinearProgressIndicator(value: done / total, minHeight: 6),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => RowTrackerPage(pattern: pattern)),
        ),
      ),
    );
  }

  Widget _content(Library library) {
    final ongoing = <(CrochetPattern, int)>[];
    var finished = 0;
    for (final pattern in [...library.saved, ...widget.samples]) {
      final done = library.progress[pattern.id] ?? 0;
      if (done == 0) continue;
      if (done >= pattern.rows.length) {
        finished++;
      } else {
        ongoing.add((pattern, done));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Row(
          children: [
            _stat('Oluşturulan', library.saved.length),
            const SizedBox(width: 10),
            _stat('Beğenilen', library.liked.length),
            const SizedBox(width: 10),
            _stat('Tamamlanan', finished),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Devam edenler',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        if (ongoing.isEmpty)
          const Text(
            'Yarım kalan modelin yok. Bir modeli açıp ilk sırayı '
            'işaretlediğinde burada görünür.',
          ),
        for (final (pattern, done) in ongoing) _ongoingCard(pattern, done),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final library = widget.library;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _header(Theme.of(context).colorScheme),
          SafeArea(
            top: false,
            minimum: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                library == null ? const LibraryStatus() : _content(library),
                const SizedBox(height: 24),
                if (library?.isAdmin ?? false) ...[
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminPage()),
                    ),
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Örnek modelleri yönet'),
                  ),
                  const SizedBox(height: 10),
                ],
                OutlinedButton.icon(
                  onPressed: _confirmLogout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Çıkış yap'),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
