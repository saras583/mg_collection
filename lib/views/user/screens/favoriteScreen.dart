import 'package:flutter/material.dart';
import 'package:mgcollection_app/views/user/screens/shirt_details_screen.dart';
import 'package:mgcollection_app/views/user/screens/shoes_detailed_screen.dart';
import 'package:mgcollection_app/views/user/screens/theme.dart';
import 'package:mgcollection_app/views/user/screens/watches_details_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final supabase = Supabase.instance.client;

  bool isLoading = true;
  List<Map<String, dynamic>> favorites = [];

  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) {
        if (!mounted) return;
        setState(() => isLoading = false);
        return;
      }

      final data = await supabase
          .from('favorites')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() {
        favorites = List<Map<String, dynamic>>.from(data);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> deleteFavorite(int index) async {
    final item = favorites[index];
    try {
      await supabase.from('favorites').delete().eq('id', item['id']);
      if (!mounted) return;
      setState(() {
        favorites.removeAt(index);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Removed from Favorites')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  void openProductDetails(Map<String, dynamic> item) {
    final product = {
      'id': item['product_id'],
      'name': item['product_name'],
      'price': item['price'],
      'image': item['image'],
      'category': item['category'],
    };

    final category = item['category']?.toString().toLowerCase() ?? '';
    final name = item['product_name']?.toString().toLowerCase() ?? '';

    if (category.contains('watch') || name.contains('watch')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WatchesDetailsScreen(product: product),
        ),
      );
    } else if (category.contains('shoe') || name.contains('shoe')) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ShoesDetailsScreen(product: product),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ShirtDetailsScreen(product: product),
        ),
      );
    }
  }

  Widget productImage(String image) {
    if (image.startsWith('http')) {
      return Image.network(
        image,
        width: 86,
        height: 86,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => imagePlaceholder(),
      );
    }

    return Image.asset(
      image,
      width: 86,
      height: 86,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => imagePlaceholder(),
    );
  }

  Widget imagePlaceholder() {
    return Container(
      width: 86,
      height: 86,
      color: AppColors.mutedSurface(context),
      child: Icon(
        Icons.image_outlined,
        color: AppColors.mutedText(context),
        size: 32,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Favorites'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 19),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : favorites.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: AppColors.crimson.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.favorite_border_rounded,
                            size: 38,
                            color: AppColors.crimson,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No Favorites Yet',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tap the heart icon on any product to save it here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.mutedText(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: loadFavorites,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = favorites[index];
                      final category = item['category']?.toString() ?? '';

                      return GestureDetector(
                        onTap: () => openProductDetails(item),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: AppColors.border(context),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                  alpha: isDark ? 0.24 : 0.04,
                                ),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: productImage(
                                  item['image']?.toString() ?? '',
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (category.isNotEmpty)
                                      Text(
                                        category.toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.7,
                                          color: isDark
                                              ? AppColors.accentLight
                                              : AppColors.accent,
                                        ),
                                      ),
                                    const SizedBox(height: 3),
                                    Text(
                                      item['product_name']?.toString() ??
                                          'No Name',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '₹${item['price'] ?? 0}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: isDark
                                            ? AppColors.accentLight
                                            : AppColors.accent,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => deleteFavorite(index),
                                icon: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.crimson
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: AppColors.crimson,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
