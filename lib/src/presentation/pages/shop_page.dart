import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:remixicon/remixicon.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../config/theme.dart';
import '../../config/responsive.dart';
import '../../config/dependencies.dart';
import '../../data/models/user_model.dart';
import '../../data/models/shop_item_model.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/repositories/shop_repository.dart';
import '../../services/ad_service.dart';
import '../widgets/glass_card.dart';
import '../bloc/settings/settings_bloc.dart';
import '../bloc/settings/settings_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  UserModel? _user;
  List<ShopItemModel> _purchasedItems = [];
  bool _isLoading = true;
  bool _isAdLoading = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = await sl<UserRepository>().getUser();
      final purchased = await sl<ShopRepository>().getPurchasedItems();
      setState(() {
        _user = user;
        _purchasedItems = purchased;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<bool> canWatchCoinAd() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = prefs.getString('coin_ad_last_date') ?? '';
    if (lastDate != today) return true;
    final count = prefs.getInt('coin_ad_count') ?? 0;
    return count < 3;
  }

  Future<void> _incrementCoinAdCount() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final lastDate = prefs.getString('coin_ad_last_date') ?? '';
    if (lastDate != today) {
      await prefs.setString('coin_ad_last_date', today);
      await prefs.setInt('coin_ad_count', 1);
    } else {
      final count = (prefs.getInt('coin_ad_count') ?? 0) + 1;
      await prefs.setInt('coin_ad_count', count);
    }
  }

  Future<void> _showRewardedAd() async {
    if (!await canWatchCoinAd()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('لقد وصلت للحد اليومي (3 مرات). عد غداً!'),
            backgroundColor: AppTheme.warningOrange,
          ),
        );
      }
      return;
    }
    setState(() => _isAdLoading = true);
    
    AdService.instance.loadRewardedAd(
      onAdLoaded: (ad) {
        setState(() => _isAdLoading = false);
        ad.show(onUserEarnedReward: (AdWithoutView ad, RewardItem reward) async {
          // Add 50 coins
          if (_user != null) {
            final updatedUser = _user!.copyWith(coins: _user!.coins + 50);
            await sl<UserRepository>().updateUser(updatedUser);

            await _incrementCoinAdCount();
            
            setState(() {
              _user = updatedUser;
            });

            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تمت إضافة 50 🪙 إلى رصيدك!'),
                  backgroundColor: AppTheme.successGreen,
                ),
              );
            }
          }
        });
      },
      onAdFailedToLoad: (error) {
        setState(() => _isAdLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('الإعلان غير متوفر حالياً، حاول لاحقاً')),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        final isDark = state.themeMode == ThemeMode.dark;
        final screenWidth = MediaQuery.of(context).size.width;
        final bannerHeight = screenWidth > 600 ? 250.0 : 180.0;
        final crossAxisCount = ResponsiveBreakpoints.gridColumns(context);

        if (_isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(gradient: isDark ? AppTheme.darkBgGradient : AppTheme.lightBgGradient),
            child: SafeArea(
              child: RefreshIndicator(
                color: AppTheme.accentGold,
                onRefresh: _loadData,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildHeroBanner(screenWidth, bannerHeight),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildCoinsBalance(),
                            const SizedBox(height: 24),
                            _buildFreeCoinsSection(),
                            const SizedBox(height: 24),
                            _buildPremiumBanner(),
                            const SizedBox(height: 48),
                            Text('ثيمات حصرية 🎨', style: Theme.of(context).textTheme.headlineLarge),
                            const SizedBox(height: 24),
                            _buildProductsGrid(crossAxisCount),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeroBanner(double width, double height) {
    return Stack(
      children: [
        _buildResponsiveImage('assets/images/shop_banner.png', width, height),
        Container(
          height: height,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [Colors.black.withValues(alpha: 0.9), Colors.transparent],
            ),
          ),
        ),
        Positioned(
          bottom: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المتجر المميز 💎', style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 28, color: Colors.white)),
              Text('خصص تطبيقك بمظهر فريد واحترافي', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70)),
            ],
          ),
        ),
        const Positioned(top: 10, left: 10, child: BackButton(color: Colors.white)),
      ],
    );
  }

  Widget _buildCoinsBalance() {
    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('رصيدك الحالي', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
          Row(
            children: [
              Text(_user?.coins.toString() ?? '0', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.accentGold)),
              const SizedBox(width: 8),
              const Icon(Remix.copper_coin_fill, color: AppTheme.accentGold, size: 28),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFreeCoinsSection() {
    return FutureBuilder<bool>(
      future: canWatchCoinAd(),
      builder: (context, snapshot) {
        final canWatch = snapshot.data ?? true;
        return GlassCard(
          onTap: (_isAdLoading || !canWatch) ? null : () => _showRewardedAd(),
          child: Row(
            children: [
              Icon(Remix.video_line, color: canWatch ? AppTheme.accentGold : Colors.white24, size: 40),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('كوينز مجانية 📺', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                    Text(
                      _isAdLoading ? 'جاري التحميل...' : canWatch ? 'شاهد إعلان واحصل على 50 كوينز (3/يوم)' : 'تم استنفاذ الحد اليومي، عد غداً!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: canWatch ? Colors.white54 : Colors.white24),
                    ),
                  ],
                ),
              ),
              if (_isAdLoading)
                const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentGold))
              else
                Icon(canWatch ? Remix.add_circle_line : Remix.close_circle_line, color: canWatch ? AppTheme.accentGold : Colors.white24, size: 28),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPremiumBanner() {
    final isPremium = _user?.isPremium ?? false;
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Icon(isPremium ? Remix.vip_crown_fill : Remix.vip_crown_line, color: AppTheme.accentGold, size: 44),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isPremium ? 'Code Master Premium ✓' : 'Code Master Premium', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white)),
                Text(
                  isPremium
                    ? 'أنت مشترك في Premium - بدون إعلانات!'
                    : 'اشترك الآن للاستمتاع بتجربة خالية من الإعلانات وفتح جميع المحتويات',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildProductsGrid(int crossAxisCount) {
    final products = [
      {'id': 'theme_dark', 'name': 'ثيم الوضع الليلي 🌙', 'price': 100, 'icon': Remix.moon_fill, 'type': 'theme'},
      {'id': 'theme_space', 'name': 'ثيم الفضاء 🚀', 'price': 150, 'icon': Remix.planet_line, 'type': 'theme'},
      {'id': 'premium_pack', 'name': 'حزمة الدروس المميزة 📦', 'price': 200, 'icon': Remix.book_3_fill, 'type': 'content'},
      {'id': 'remove_ads_24h', 'name': 'إخفاء الإعلانات 24 ساعة 🚫', 'price': 50, 'icon': Remix.advertisement_line, 'type': 'ads'},
      {'id': 'remove_ads_perm', 'name': 'إخفاء الإعلانات نهائياً 🔒', 'price': 500, 'icon': Remix.shield_check_line, 'type': 'ads'},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final p = products[index];
        final isPurchased = _purchasedItems.any((item) => item.itemName == p['name']);
        
        return GlassCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(p['icon'] as IconData, color: AppTheme.accentGold, size: 48),
              const SizedBox(height: 12),
              Text(p['name'] as String, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white), textAlign: TextAlign.center),
              const SizedBox(height: 8),
              if (isPurchased)
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Remix.checkbox_circle_fill, color: AppTheme.successGreen, size: 18),
                    SizedBox(width: 4),
                    Text('ممتلك', style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold)),
                  ],
                )
              else ...[
                Text('${p['price']} 🪙', style: Theme.of(context).textTheme.labelLarge?.copyWith(color: AppTheme.accentGold, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 36,
                  child: ElevatedButton(
                    onPressed: () => _purchaseProduct(p),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentGold,
                      foregroundColor: Colors.black,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('شراء', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _purchaseProduct(Map<String, dynamic> product) async {
    if (_user == null) return;

    final price = product['price'] as int;
    final name = product['name'] as String;
    final id = product['id'] as String;

    if (_user!.coins < price) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('رصيدك غير كافٍ! اكسب المزيد من الكوينز أولاً.'),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    final isPermAdRemoval = id == 'remove_ads_perm';
    final is24hAdRemoval = id == 'remove_ads_24h';
    final updatedUser = _user!.copyWith(
      coins: _user!.coins - price,
      isPremium: isPermAdRemoval ? true : _user!.isPremium,
    );
    await sl<UserRepository>().updateUser(updatedUser);

    if (is24hAdRemoval) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('ads_disabled_until', DateTime.now().add(const Duration(hours: 24)).toIso8601String());
    }

    final item = ShopItemModel(
      id: id,
      userId: 'default_user',
      itemName: name,
      itemType: product['type'] as String,
      isPurchased: true,
      isActive: true,
      purchasedAt: DateTime.now().toIso8601String(),
    );
    await sl<ShopRepository>().purchaseItem(item);

    setState(() {
      _user = updatedUser;
      _purchasedItems = [..._purchasedItems, item];
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم شراء $name بنجاح! 🎉'),
          backgroundColor: AppTheme.successGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Widget _buildResponsiveImage(String path, double width, double height) {
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: width,
          height: height,
          decoration: const BoxDecoration(gradient: AppTheme.goldGradient),
          child: const Center(child: Icon(Remix.image_line, color: Colors.white, size: 30)),
        );
      },
    );
  }
}
