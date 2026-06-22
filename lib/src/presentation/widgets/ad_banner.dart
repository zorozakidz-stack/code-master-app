import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:remixicon/remixicon.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../services/ad_service.dart';
import '../../config/dependencies.dart';
import '../../config/theme.dart';
import '../../data/repositories/user_repository.dart';

class AdBannerWidget extends StatefulWidget {
  const AdBannerWidget({super.key});

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _adsDisabled = false;

  @override
  void initState() {
    super.initState();
    _checkAdStatus();
  }

  Future<void> _checkAdStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final adsDisabledUntil = prefs.getString('ads_disabled_until');
    bool disabled = false;
    if (adsDisabledUntil != null) {
      final expiry = DateTime.parse(adsDisabledUntil);
      if (expiry.isAfter(DateTime.now())) {
        disabled = true;
      } else {
        await prefs.remove('ads_disabled_until');
      }
    }
    if (!disabled) {
      final premium = await sl<UserRepository>().isPremium();
      disabled = premium;
    }
    setState(() => _adsDisabled = disabled);
    if (!disabled) _loadAd();
  }

  void _loadAd() {
    final ad = AdService.instance.createBannerAd(
      onAdLoaded: (ad) {
        setState(() {
          _isLoaded = true;
        });
      },
      onAdFailedToLoad: (ad, error) {
        ad.dispose();
        debugPrint('BannerAd failed to load: $error');
      },
    );

    if (ad != null) {
      _bannerAd = ad;
      _bannerAd!.load();
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_adsDisabled) {
      return Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Remix.vip_crown_fill,
                color: AppTheme.accentGold, size: 16),
            const SizedBox(width: 6),
            const Text('Code Master Premium',
                style: TextStyle(
                    color: AppTheme.accentGold,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }
    if (_isLoaded && _bannerAd != null) {
      return Container(
        alignment: Alignment.center,
        width: _bannerAd!.size.width.toDouble(),
        height: _bannerAd!.size.height.toDouble(),
        child: AdWidget(ad: _bannerAd!),
      );
    }
    return const SizedBox.shrink();
  }
}
