import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/pattern.dart';
import '../services/pattern_loader.dart';
import '../services/saved_patterns.dart';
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
  final Set<int> _liked = {};

  @override
  void initState() {
    super.initState();
    _loadPatterns();
    loadSavedPatterns();
  }

  Future<void> _loadPatterns() async {
    final patterns = await loadSamplePatterns();
    final prefs = await SharedPreferences.getInstance();
    final likedIds = prefs.getStringList('liked') ?? [];
    if (!mounted) return;
    setState(() {
      _patterns = patterns;
      for (final id in likedIds) {
        final index = patterns.indexWhere((p) => p.id == id);
        if (index != -1) _liked.add(index);
      }
    });
  }

  Future<void> _toggleLike(int index) async {
    setState(() {
      if (!_liked.add(index)) _liked.remove(index);
    });
    // Liste sırası değişebileceği için index değil id saklanır.
    final likedIds = [for (final i in _liked) _patterns[i].id!];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('liked', likedIds);
  }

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
    if (ok == true) await deletePattern(pattern.id!);
  }

  Widget _savedBody(List<CrochetPattern> saved) {
    if (saved.isEmpty && _liked.isEmpty) {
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
          if (_liked.isNotEmpty) ...[
            const Text('Beğendiğim örnekler', style: heading),
            const SizedBox(height: 12),
            PatternGrid(
              children: [
                for (final i in _liked)
                  PatternCard(
                    pattern: _patterns[i],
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
    final pages = [
      HomePage(
        patterns: _patterns,
        liked: _liked,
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
        body: ValueListenableBuilder(
          valueListenable: savedPatterns,
          builder: (context, saved, _) => _savedBody(saved),
        ),
      ),
      const ProfilePage(),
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
