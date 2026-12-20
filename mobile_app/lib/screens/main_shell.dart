import 'dart:io';

import 'package:flutter/material.dart';

import '../models/pattern.dart';
import '../services/library.dart';
import '../services/pattern_loader.dart';
import '../widgets/library_status.dart';
import '../widgets/pattern_card.dart';
import 'create_page.dart';
import 'home_page.dart';
import 'profile_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  List<CrochetPattern> _patterns = [];

  /// Uygulamayla gelen örnekler, ardından adminin ekledikleri.
  List<CrochetPattern> get _samples => [
    ..._patterns,
    ...?library.value?.samples,
  ];

  @override
  void initState() {
    super.initState();
    _loadPatterns();
    loadLibrary();
  }

  Future<void> _loadPatterns() async {
    final patterns = await loadSamplePatterns();
    if (!mounted) return;
    setState(() {
      _patterns = patterns;
    });
  }

  Future<void> _toggleLike(int index) => runOrNotify(context, () async {
    if (library.value == null) await loadLibrary();
    final current = library.value;
    if (current == null) {
      throw HttpException(libraryError.value ?? 'Kayıtların yüklenemedi.');
    }
    final id = _samples[index].id!;
    await setLiked(id, !current.liked.contains(id));
  });

  Future<void> _confirmDelete(CrochetPattern pattern) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Model silinsin mi?'),
        content: Text(
          '"${pattern.title}" modeli, fotoğrafı ve sıra ilerlemesi silinecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await runOrNotify(context, () => deletePattern(pattern.id!));
  }

  Widget _savedBody(Library? library, Set<int> liked) {
    if (library == null) {
      return const SafeArea(
        top: false,
        minimum: EdgeInsets.symmetric(horizontal: 16),
        child: SingleChildScrollView(child: LibraryStatus()),
      );
    }
    final saved = library.saved;
    if (saved.isEmpty && liked.isEmpty) {
      return const Center(child: Text('Henüz kaydedilen model yok'));
    }
    const heading = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    return SafeArea(
      top: false,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (saved.isNotEmpty) ...[
            const Text('Fotoğraftan oluşturduklarım', style: heading),
            const SizedBox(height: 12),
            PatternGrid(
              children: [
                for (final pattern in saved)
                  PatternCard(
                    pattern: pattern,
                    onDelete: () => _confirmDelete(pattern),
                  ),
              ],
            ),
            const SizedBox(height: 24),
          ],
          if (liked.isNotEmpty) ...[
            const Text('Beğendiğim örnekler', style: heading),
            const SizedBox(height: 12),
            PatternGrid(
              children: [
                for (final i in liked)
                  PatternCard(
                    pattern: _samples[i],
                    isLiked: true,
                    onLikeTap: () => _toggleLike(i),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: library,
      builder: (context, value, _) => _page(value),
    );
  }

  Widget _page(Library? library) {
    final liked = {
      for (var i = 0; i < _samples.length; i++)
        if (library?.liked.contains(_samples[i].id) ?? false) i,
    };
    final pages = [
      HomePage(
        patterns: _samples,
        liked: liked,
        onLikeTap: _toggleLike,
        onCreateTap: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      const CreatePage(),
      Scaffold(
        appBar: AppBar(title: const Text('Kaydedilenler')),
        body: _savedBody(library, liked),
      ),
      ProfilePage(samples: _samples, library: library),
    ];
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Ana sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_photo_alternate_outlined),
            selectedIcon: Icon(Icons.add_photo_alternate),
            label: 'Oluştur',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Kaydedilenler',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
