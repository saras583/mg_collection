import 'package:flutter/material.dart';
import 'package:mgcollection_app/views/user/screens/shirt_details_screen.dart';
import 'package:mgcollection_app/views/user/screens/theme.dart';
import 'package:mgcollection_app/widget/product_card.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();

  String selectedFilter = 'Default';
  String _orderBy = 'id';
  bool _ascending = true;
  bool _showSearch = false;
  String _searchQuery = '';

  static const int _pageSize = 6;
  int _currentPage = 1;
  int _totalPages = 1;
  bool _isLoading = false;

  List<Map<String, dynamic>> _products = [];

  final List<Map<String, String>> _filterOptions = const [
    {'label': 'All', 'value': 'Default'},
    {'label': 'Top Rated', 'value': 'Rating'},
    {'label': 'Price: Low-High', 'value': 'Low to High'},
    {'label': 'Price: High-Low', 'value': 'High to Low'},
    {'label': 'A-Z', 'value': 'A-Z'},
  ];

  List<Map<String, dynamic>> get _visibleProducts {
    if (_searchQuery.trim().isEmpty) return _products;
    final query = _searchQuery.trim().toLowerCase();
    return _products.where((p) {
      final name = (p['name'] ?? '').toString().toLowerCase();
      final category = (p['category'] ?? '').toString().toLowerCase();
      return name.contains(query) || category.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _loadPage(1);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPage(int page) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final from = (page - 1) * _pageSize;
      final to = from + _pageSize - 1;

      final countResponse = await supabase
          .from('products')
          .select('id')
          .order(_orderBy, ascending: _ascending);

      final dataResponse = await supabase
          .from('products')
          .select()
          .order(_orderBy, ascending: _ascending)
          .range(from, to);

      final total = (countResponse as List).length;
      final list = List<Map<String, dynamic>>.from(dataResponse);

      if (!mounted) return;
      setState(() {
        _products = list;
        _currentPage = page;
        _totalPages = (total / _pageSize).ceil().clamp(1, 9999);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      debugPrint('Error loading products: $e');
    }
  }

  void _applyFilter(String value) {
    setState(() {
      selectedFilter = value;
      switch (value) {
        case 'Low to High':
          _orderBy = 'price';
          _ascending = true;
          break;
        case 'High to Low':
          _orderBy = 'price';
          _ascending = false;
          break;
        case 'A-Z':
          _orderBy = 'name';
          _ascending = true;
          break;
        case 'Rating':
          _orderBy = 'rating';
          _ascending = false;
          break;
        default:
          _orderBy = 'id';
          _ascending = true;
      }
    });
    _loadPage(1);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final visible = _visibleProducts;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Best Sellers',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                      Text(
                        'Most loved pieces this season',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedText(context),
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _showSearch = !_showSearch;
                        if (!_showSearch) {
                          _searchController.clear();
                          _searchQuery = '';
                        }
                      });
                    },
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border(context)),
                      ),
                      child: Icon(
                        _showSearch ? Icons.close_rounded : Icons.search_rounded,
                        size: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_showSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Filter bestsellers on this page...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.mutedText(context),
                    ),
                  ),
                ),
              ),
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filterOptions.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final opt = _filterOptions[index];
                  final isSelected = selectedFilter == opt['value'];
                  return GestureDetector(
                    onTap: () => _applyFilter(opt['value']!),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? (isDark ? AppColors.accentLight : AppColors.accent)
                            : Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: isSelected
                              ? Colors.transparent
                              : AppColors.border(context),
                        ),
                      ),
                      child: Text(
                        opt['label']!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? (isDark ? AppColors.darkBg : Colors.white)
                              : Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : visible.isEmpty
                      ? Center(
                          child: Text(
                            'No products found',
                            style: TextStyle(
                              color: AppColors.mutedText(context),
                              fontSize: 15,
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          itemCount: visible.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: 0.68,
                          ),
                          itemBuilder: (context, index) {
                            final product = visible[index];
                            return ProductCard(
                              name: product['name']?.toString() ?? '',
                              category: product['category']?.toString() ?? '',
                              image: product['image']?.toString() ?? '',
                              price: (product['price'] as num?) ?? 0,
                              rating: (product['rating'] as num?) ?? 0,
                              actionIcon: Icons.shopping_bag_outlined,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ShirtDetailsScreen(product: product),
                                  ),
                                );
                              },
                            );
                          },
                        ),
            ),
            if (!_isLoading)
              Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _NavButton(
                      icon: Icons.chevron_left_rounded,
                      enabled: _currentPage > 1,
                      onTap: () => _loadPage(_currentPage - 1),
                      isDark: isDark,
                    ),
                    const SizedBox(width: 8),
                    ..._buildPageNumbers(isDark),
                    const SizedBox(width: 8),
                    _NavButton(
                      icon: Icons.chevron_right_rounded,
                      enabled: _currentPage < _totalPages,
                      onTap: () => _loadPage(_currentPage + 1),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPageNumbers(bool isDark) {
    final List<Widget> widgets = [];
    final Set<int> pagesToShow = {1, _totalPages};
    for (int i = _currentPage - 1; i <= _currentPage + 1; i++) {
      if (i >= 1 && i <= _totalPages) pagesToShow.add(i);
    }

    final sorted = pagesToShow.toList()..sort();

    int? prev;
    for (final page in sorted) {
      if (prev != null && page - prev > 1) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '...',
              style: TextStyle(
                color: AppColors.mutedText(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }

      final isActive = page == _currentPage;
      widgets.add(
        GestureDetector(
          onTap: isActive ? null : () => _loadPage(page),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 38,
            height: 38,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: isActive
                  ? (isDark ? AppColors.accentLight : AppColors.accent)
                  : Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive ? Colors.transparent : AppColors.border(context),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              '$page',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: isActive
                    ? (isDark ? AppColors.darkBg : Colors.white)
                    : Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
        ),
      );

      prev = page;
    }

    return widgets;
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;
  final bool isDark;

  const _NavButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: enabled
              ? Theme.of(context).cardColor
              : AppColors.mutedSurface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border(context)),
        ),
        alignment: Alignment.center,
        child: Icon(
          icon,
          size: 20,
          color: enabled
              ? Theme.of(context).colorScheme.onSurface
              : AppColors.mutedText(context).withValues(alpha: 0.45),
        ),
      ),
    );
  }
}
