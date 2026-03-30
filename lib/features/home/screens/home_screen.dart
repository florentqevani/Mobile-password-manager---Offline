import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/vault_item.dart';
import '../../../data/repositories/vault_repository.dart';
import '../../passwords/screens/passwords_screen.dart';
import '../../notes/screens/notes_screen.dart';
import '../../cards/screens/cards_screen.dart';
import '../../settings/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<VaultRepository>().loadAll();
    if (mounted) setState(() => _loaded = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final screens = [
      const _DashboardView(),
      const PasswordsScreen(),
      const NotesScreen(),
      const CardsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.key_rounded),
              label: 'Passwords',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.note_alt_rounded),
              label: 'Notes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.credit_card_rounded),
              label: 'Cards',
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final repo = context.watch<VaultRepository>();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  size: 18,
                  color: Colors.black,
                ),
              ),
              const SizedBox(width: 10),
              const Text('Vault'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // Quick stats
              _StatsRow(repo: repo),
              const SizedBox(height: 24),
              const Text(
                'Categories',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              _CategoryGrid(repo: repo),
              const SizedBox(height: 24),
              // Recent items
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Recent Items',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${repo.totalCount} total',
                    style: TextStyle(fontSize: 13, color: AppTheme.onSurface),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _RecentItems(repo: repo),
            ]),
          ),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final VaultRepository repo;
  const _StatsRow({required this.repo});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primary.withValues(alpha: 0.15),
            AppTheme.primary.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            label: 'Total',
            value: '${repo.totalCount}',
            icon: Icons.inventory_2_rounded,
          ),
          _StatItem(
            label: 'Passwords',
            value: '${repo.countByType(VaultItemType.password)}',
            icon: Icons.key_rounded,
          ),
          _StatItem(
            label: 'Favorites',
            value: '${repo.favorites.length}',
            icon: Icons.star_rounded,
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primary, size: 22),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.onSurface)),
      ],
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final VaultRepository repo;
  const _CategoryGrid({required this.repo});

  @override
  Widget build(BuildContext context) {
    final categories = [
      _CategoryData(
        'Passwords',
        Icons.key_rounded,
        repo.countByType(VaultItemType.password),
        const Color(0xFF4FC3F7),
      ),
      _CategoryData(
        'Secure Notes',
        Icons.note_alt_rounded,
        repo.countByType(VaultItemType.note),
        const Color(0xFF81C784),
      ),
      _CategoryData(
        'Credit Cards',
        Icons.credit_card_rounded,
        repo.countByType(VaultItemType.card),
        const Color(0xFFFFB74D),
      ),
      _CategoryData(
        'Favorites',
        Icons.star_rounded,
        repo.favorites.length,
        const Color(0xFFE57373),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: categories.map((c) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: c.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(c.icon, color: c.color, size: 18),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    c.label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${c.count}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: c.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _CategoryData {
  final String label;
  final IconData icon;
  final int count;
  final Color color;
  const _CategoryData(this.label, this.icon, this.count, this.color);
}

class _RecentItems extends StatelessWidget {
  final VaultRepository repo;
  const _RecentItems({required this.repo});

  @override
  Widget build(BuildContext context) {
    final items = List<VaultItem>.from(repo.getByType(VaultItemType.password))
      ..addAll(repo.getByType(VaultItemType.note))
      ..addAll(repo.getByType(VaultItemType.card))
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    final recent = items.take(5).toList();

    if (recent.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: AppTheme.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              Icons.add_circle_outline_rounded,
              size: 40,
              color: AppTheme.subtle,
            ),
            const SizedBox(height: 12),
            Text(
              'No items yet',
              style: TextStyle(color: AppTheme.onSurface, fontSize: 15),
            ),
            const SizedBox(height: 4),
            Text(
              'Add your first password, note, or card',
              style: TextStyle(color: AppTheme.subtle, fontSize: 13),
            ),
          ],
        ),
      );
    }

    return Column(
      children: recent.map((item) {
        IconData icon;
        Color color;
        switch (item.type) {
          case VaultItemType.password:
            icon = Icons.key_rounded;
            color = const Color(0xFF4FC3F7);
          case VaultItemType.note:
            icon = Icons.note_alt_rounded;
            color = const Color(0xFF81C784);
          case VaultItemType.card:
            icon = Icons.credit_card_rounded;
            color = const Color(0xFFFFB74D);
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.card,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      item.type.name[0].toUpperCase() +
                          item.type.name.substring(1),
                      style: TextStyle(fontSize: 12, color: AppTheme.onSurface),
                    ),
                  ],
                ),
              ),
              if (item.isFavorite)
                Icon(Icons.star_rounded, size: 18, color: AppTheme.primary),
            ],
          ),
        );
      }).toList(),
    );
  }
}
