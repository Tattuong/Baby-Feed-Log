import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/iap_constants.dart';
import '../../models/feed_log.dart';
import '../../providers/locale_provider.dart';
import '../../providers/feed_provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_toast.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import '../main_shell.dart';
import '../privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final theme = context.watch<ThemeProvider>();
    final locale = context.watch<LocaleProvider>();

    return AppPageScaffold(
      title: AppStrings.t(context, 'settingsTitle'),
      subtitle: AppStrings.t(context, 'settingsSubtitle'),
      actions: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: CoinBalanceChip(onTap: () => CoinPurchaseSheet.show(context)),
        ),
      ],
      children: [
        AppSectionHeader(AppStrings.t(context, 'editBaby'), icon: Icons.child_care_rounded),
        _BabyProfileSection(shop: shop),
        const SizedBox(height: 8),
        AppSectionHeader(AppStrings.t(context, 'activeCustomization'), icon: Icons.palette_outlined),
        AppSettingTile(
          icon: Icons.palette_outlined,
          title: AppStrings.t(context, 'activeTheme'),
          subtitle: AppStrings.t(context, _themeNameKey(shop.activeThemeId)),
        ),
        const SizedBox(height: 8),
        AppSettingTile(
          icon: Icons.layers_outlined,
          title: AppStrings.t(context, 'activeBackground'),
          subtitle: AppStrings.t(context, _bgNameKey(shop.activeBackgroundId)),
        ),
        const SizedBox(height: 8),
        AppSettingTile(
          icon: Icons.style_outlined,
          title: AppStrings.t(context, 'activeSkin'),
          subtitle: AppStrings.t(context, _skinNameKey(shop.activeSkinId)),
        ),
        AppSectionHeader(AppStrings.t(context, 'appearance'), icon: Icons.dark_mode_outlined),
        AppGlassCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            secondary: Container(
              width: 40,
              height: 40,
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.dark_mode_outlined, color: AppColors.primary, size: 20),
            ),
            title: Text(AppStrings.t(context, 'darkMode'), style: AppTypography.labelBold(size: 14)),
            value: theme.isDarkMode,
            onChanged: (_) => theme.toggleTheme(),
          ),
        ),
        AppSectionHeader(AppStrings.t(context, 'premiumFeatures'), icon: Icons.workspace_premium_outlined),
        if (shop.hasExportData) ...[
          AppSettingTile(
            icon: Icons.file_download_outlined,
            title: AppStrings.t(context, 'exportData'),
            subtitle: AppStrings.t(context, 'exportDataDesc'),
            trailing: const Icon(Icons.share_outlined, color: AppColors.primary),
            onTap: () => _exportData(context),
          ),
          const SizedBox(height: 8),
        ],
        AppSectionHeader(AppStrings.t(context, 'other'), icon: Icons.more_horiz_rounded),
        AppSettingTile(
          icon: Icons.language_outlined,
          title: AppStrings.t(context, 'language'),
          subtitle: locale.isVietnamese ? AppStrings.t(context, 'vietnamese') : AppStrings.t(context, 'english'),
          onTap: () => _pickLanguage(context, locale),
        ),
        const SizedBox(height: 8),
        AppSettingTile(
          icon: Icons.stars_rounded,
          title: AppStrings.t(context, 'openShop'),
          subtitle: AppStrings.t(context, 'openShopDesc'),
          iconColor: AppColors.coin,
          onTap: () => MainShell.of(context)?.openShop(),
        ),
        const SizedBox(height: 8),
        AppSettingTile(
          icon: Icons.privacy_tip_outlined,
          title: AppStrings.t(context, 'privacyPolicy'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen())),
        ),
        const SizedBox(height: 24),
        Center(
          child: Text(
            AppStrings.t(context, 'copyright'),
            style: TextStyle(color: AppColors.onSurfaceVariant.withValues(alpha: 0.6), fontSize: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _exportData(BuildContext context) async {
    final text = context.read<FeedProvider>().exportAll((key) => AppStrings.t(context, key));
    if (text.isEmpty) {
      AppToast.show(context, title: AppStrings.t(context, 'exportEmpty'));
      return;
    }
    await Share.share('BabyNest Export\n\n$text');
    AppToast.show(context, title: AppStrings.t(context, 'exportDone'));
  }

  Future<void> _pickLanguage(BuildContext context, LocaleProvider locale) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Text('🇺🇸', style: TextStyle(fontSize: 22)),
                  title: Text(AppStrings.t(context, 'english')),
                  trailing: !locale.isVietnamese ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                  onTap: () async {
                    await locale.setEnglish();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
                ListTile(
                  leading: const Text('🇻🇳', style: TextStyle(fontSize: 22)),
                  title: Text(AppStrings.t(context, 'vietnamese')),
                  trailing: locale.isVietnamese ? const Icon(Icons.check_rounded, color: AppColors.primary) : null,
                  onTap: () async {
                    await locale.setVietnamese();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _themeNameKey(String id) => switch (id) {
        'theme_sunset' => 'shopThemeSunset',
        'theme_midnight' => 'shopThemeMidnight',
        'theme_tropical' => 'shopThemeTropical',
        'theme_sakura' => 'shopThemeSakura',
        _ => 'themeDefault',
      };

  String _bgNameKey(String id) => switch (id) {
        'bg_sunrise' => 'shopBgSunrise',
        'bg_ocean' => 'shopBgOcean',
        'bg_aurora' => 'shopBgAurora',
        'bg_galaxy' => 'shopBgGalaxy',
        _ => 'bgDefault',
      };

  String _skinNameKey(String id) => switch (id) {
        'skin_neon' => 'shopSkinNeon',
        'skin_classic' => 'shopSkinClassic',
        'skin_glass' => 'shopSkinGlass',
        _ => 'skinDefault',
      };
}

class _BabyProfileSection extends StatelessWidget {
  final ShopProvider shop;

  const _BabyProfileSection({required this.shop});

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedProvider>();

    return Column(
      children: [
        AppSettingTile(
          icon: Icons.edit_outlined,
          title: AppStrings.t(context, 'babyName'),
          subtitle: feed.activeBaby.name,
          onTap: () => _editBabyName(context, feed.activeBaby),
        ),
        if (feed.babies.length > 1) ...[
          const SizedBox(height: 8),
          AppGlassCard(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: feed.babies.map((baby) {
                final selected = baby.id == feed.activeBabyId;
                return ChoiceChip(
                  label: Text(baby.name),
                  selected: selected,
                  onSelected: (_) => feed.setActiveBaby(baby.id),
                );
              }).toList(),
            ),
          ),
        ],
        if (shop.hasMultiBaby) ...[
          const SizedBox(height: 8),
          AppSettingTile(
            icon: Icons.person_add_outlined,
            title: AppStrings.t(context, 'addBaby'),
            onTap: () => _addBaby(context),
          ),
        ] else if (feed.babies.length >= IapConstants.freeBabyLimit) ...[
          const SizedBox(height: 8),
          AppGlassCard(
            padding: const EdgeInsets.all(12),
            radius: 14,
            onTap: () => MainShell.of(context)?.openShop(),
            child: Row(
              children: [
                const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.warning),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    AppStrings.t(context, 'multiBabyLocked'),
                    style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _editBabyName(BuildContext context, BabyProfile baby) async {
    final ctrl = TextEditingController(text: baby.name);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'editBaby')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: AppStrings.t(context, 'babyName')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    await context.read<FeedProvider>().updateBaby(baby.copyWith(name: name));
    if (context.mounted) AppToast.show(context, title: AppStrings.t(context, 'logSaved'));
  }

  Future<void> _addBaby(BuildContext context) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.t(context, 'addBaby')),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: InputDecoration(labelText: AppStrings.t(context, 'babyName')),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(AppStrings.t(context, 'cancel'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, ctrl.text.trim()), child: Text(AppStrings.t(context, 'save'))),
        ],
      ),
    );
    if (name == null || name.isEmpty || !context.mounted) return;
    final ok = await context.read<FeedProvider>().addBaby(name, allowMulti: shop.hasMultiBaby);
    if (!context.mounted) return;
    AppToast.show(
      context,
      title: ok ? AppStrings.t(context, 'logSaved') : AppStrings.t(context, 'multiBabyLocked'),
    );
  }
}
