import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../theme/app_theme.dart';
import '../widgets/clothing_image.dart';

enum _Sort { byDefault, priceAsc, priceDesc }

const _sortLabels = {
  _Sort.byDefault: 'Par défaut',
  _Sort.priceAsc: 'Prix croissant',
  _Sort.priceDesc: 'Prix décroissant',
};

class BuyPage extends StatefulWidget {
  final void Function(Clothing) onSelect;
  const BuyPage({super.key, required this.onSelect});

  @override
  State<BuyPage> createState() => _BuyPageState();
}

class _BuyPageState extends State<BuyPage> {
  final Stream<List<Clothing>> _stream = ClothingService().watchAll();
  final _searchCtrl = TextEditingController();
  final Set<String> _favorites = {}; // cœurs : uniquement visuels
  String _filter = 'Tous';
  _Sort _sort = _Sort.byDefault;
  bool _grid = true; // false = ouvrir la page en liste

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// Applique la recherche, le filtre de catégorie et le tri.
  List<Clothing> _apply(List<Clothing> items) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final list = items.where((c) {
      final okCategory = _filter == 'Tous' || c.category == _filter;
      final okSearch =
          q.isEmpty ||
          c.title.toLowerCase().contains(q) ||
          c.brand.toLowerCase().contains(q);
      return okCategory && okSearch;
    }).toList();

    switch (_sort) {
      case _Sort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case _Sort.byDefault:
        break;
    }
    return list;
  }

  void _toggleFavorite(String id) {
    setState(() {
      if (!_favorites.add(id)) _favorites.remove(id);
    });
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 200),
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ink, Color(0xFF3A332B)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -80,
            child: Text(
              kAppName[0],
              style: AppTheme.serif(
                320,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 40, height: 2, color: AppColors.gold),
                const SizedBox(height: 14),
                Text(
                  'COLLECTION HIVER',
                  style: AppTheme.caps(size: 11, color: AppColors.gold),
                ),
                const SizedBox(height: 10),
                Text(
                  'Le chic, sans effort.',
                  style: AppTheme.serif(34, color: Colors.white, height: 1.15),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Pièces intemporelles • Sélection exclusive',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label) {
    final selected = _filter == label;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _filter = label),
      backgroundColor: Colors.white,
      selectedColor: AppColors.ink,
      side: BorderSide(color: selected ? AppColors.ink : AppColors.line),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2)),
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.ink,
        fontSize: 13,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _sortMenu() {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<_Sort>(
          value: _sort,
          icon: const Icon(Icons.expand_more, size: 20),
          style: const TextStyle(color: AppColors.ink, fontSize: 13),
          items: [
            for (final s in _Sort.values)
              DropdownMenuItem(value: s, child: Text(_sortLabels[s]!)),
          ],
          onChanged: (s) => setState(() => _sort = s ?? _Sort.byDefault),
        ),
      ),
    );
  }

  Widget _viewToggle() {
    Widget button(IconData icon, bool value, String tip) {
      final active = _grid == value;
      return IconButton(
        tooltip: tip,
        iconSize: 20,
        visualDensity: VisualDensity.compact,
        color: active ? Colors.white : AppColors.muted,
        style: IconButton.styleFrom(
          backgroundColor: active ? AppColors.ink : Colors.transparent,
          shape: const RoundedRectangleBorder(),
        ),
        icon: Icon(icon),
        onPressed: () => setState(() => _grid = value),
      );
    }

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(Icons.grid_view, true, 'Grille'),
          button(Icons.view_list, false, 'Liste'),
        ],
      ),
    );
  }

  Widget _toolbar(List<String> categories, int count) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 22),
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Rechercher une pièce ou une marque',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchCtrl.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () => setState(_searchCtrl.clear),
                  ),
          ),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in categories)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _chip(c),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: Text(
                '$count PIÈCE${count > 1 ? 'S' : ''}',
                style: AppTheme.caps(),
              ),
            ),
            _sortMenu(),
            const SizedBox(width: 8),
            _viewToggle(),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _noResult() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 44, color: AppColors.muted),
          const SizedBox(height: 14),
          Text('Aucun résultat', style: AppTheme.serif(22)),
          const SizedBox(height: 6),
          const Text(
            'Essayez une autre recherche ou un autre filtre.',
            style: TextStyle(color: AppColors.muted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Clothing>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snapshot.data!;
        if (items.isEmpty) {
          return const Center(child: Text('Aucun vêtement'));
        }

        final names =
            items
                .map((c) => c.category)
                .where((c) => c.isNotEmpty)
                .toSet()
                .toList()
              ..sort();
        final categories = ['Tous', ...names];
        final shown = _apply(items);

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [_hero(), _toolbar(categories, shown.length)],
                    ),
                  ),
                ),
                if (shown.isEmpty)
                  SliverToBoxAdapter(child: _noResult())
                else if (_grid)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 260,
                            mainAxisSpacing: 20,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.6,
                          ),
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final c = shown[i];
                        return _GridCard(
                          clothing: c,
                          favorite: _favorites.contains(c.id),
                          onTap: () => widget.onSelect(c),
                          onFavorite: () => _toggleFavorite(c.id),
                        );
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                    sliver: SliverList.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) {
                        final c = shown[i];
                        return _ListCard(
                          clothing: c,
                          onTap: () => widget.onSelect(c),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Carte produit de la grille : image portrait, cœur, étiquette de taille.
class _GridCard extends StatefulWidget {
  final Clothing clothing;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  const _GridCard({
    required this.clothing,
    required this.favorite,
    required this.onTap,
    required this.onFavorite,
  });

  @override
  State<_GridCard> createState() => _GridCardState();
}

class _GridCardState extends State<_GridCard> {
  bool _hover = false;

  Widget _heart() {
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: widget.onFavorite,
        child: Padding(
          padding: const EdgeInsets.all(7),
          child: Icon(
            widget.favorite ? Icons.favorite : Icons.favorite_border,
            size: 18,
            color: widget.favorite ? const Color(0xFFB3261E) : AppColors.ink,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.clothing;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: _hover ? AppColors.ink : AppColors.line),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRect(
                        child: ColoredBox(
                          color: AppColors.sand,
                          child: AnimatedScale(
                            scale: _hover ? 1.06 : 1,
                            duration: const Duration(milliseconds: 280),
                            child: ClothingImage(source: c.imageUrl),
                          ),
                        ),
                      ),
                      Positioned(top: 8, right: 8, child: _heart()),
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          color: Colors.white.withValues(alpha: 0.92),
                          child: Text(
                            'Taille ${c.size}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.brand.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.caps(size: 10, color: AppColors.gold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        c.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.serif(15, height: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${c.price.toStringAsFixed(2)} €',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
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
}

/// Carte produit en mode liste.
class _ListCard extends StatelessWidget {
  final Clothing clothing;
  final VoidCallback onTap;
  const _ListCard({required this.clothing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = clothing;

    return Container(
      height: 150,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: [
              SizedBox(
                width: 115,
                height: 150,
                child: ColoredBox(
                  color: AppColors.sand,
                  child: ClothingImage(source: c.imageUrl),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            c.category.toUpperCase(),
                            style: AppTheme.caps(
                              size: 10,
                              color: AppColors.gold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            c.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.serif(17, height: 1.2),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            c.brand,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Taille ${c.size}',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            '${c.price.toStringAsFixed(2)} €',
                            style: AppTheme.serif(19, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
