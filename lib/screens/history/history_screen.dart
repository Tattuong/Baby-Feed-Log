import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/iap_constants.dart';
import '../../models/feed_log.dart';
import '../../providers/feed_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/ad_banner_placeholder.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import '../main_shell.dart';
import '../home/add_log_screen.dart';
import '../home/home_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  FeedLogType? _filter;

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedProvider>();
    final shop = context.watch<ShopProvider>();
    final logs = feed.logsForBaby(feed.activeBabyId, unlimitedHistory: shop.hasUnlimitedHistory);
    final filtered = _filter == null ? logs : logs.where((l) => l.type == _filter).toList();

    return AppPageScaffold(
      title: AppStrings.t(context, 'historyTitle'),
      subtitle: AppStrings.t(context, 'historySubtitle'),
      actions: [
        IconButton(
          onPressed: () => shareTodaySummary(context),
          icon: const Icon(Icons.share_outlined),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4, right: 4),
          child: CoinBalanceChip(onTap: () => CoinPurchaseSheet.show(context)),
        ),
      ],
      children: [
        const AdBannerPlaceholder(),
        if (!shop.hasUnlimitedHistory)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AppGlassCard(
              padding: const EdgeInsets.all(12),
              radius: 14,
              onTap: () => MainShell.of(context)?.openShop(),
              child: Row(
                children: [
                  const Icon(Icons.lock_outline_rounded, size: 18, color: AppColors.warning),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      AppStrings.t(context, 'historyLimited', {'days': '${IapConstants.freeHistoryDays}'}),
                      style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.primary),
                ],
              ),
            ),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppFilterChip(
                label: AppStrings.t(context, 'filterAll'),
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              ...FeedLogType.values.map(
                (t) => AppFilterChip(
                  label: AppStrings.t(context, t.nameKey),
                  selected: _filter == t,
                  onTap: () => setState(() => _filter = t),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          AppEmptyState(icon: Icons.history_rounded, message: AppStrings.t(context, 'historyEmpty'))
        else
          ...filtered.map(
            (log) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _HistoryTile(
                log: log,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddLogScreen(type: log.type, existing: log)),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final FeedLog log;
  final VoidCallback onTap;

  const _HistoryTile({required this.log, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppGlassCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: log.type.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(log.type.icon, color: log.type.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.t(context, log.type.nameKey), style: AppTypography.labelBold(size: 14)),
                const SizedBox(height: 2),
                Text(_subtitle(context), style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(
                  '${AppStrings.formatDate(log.timestamp)} · ${AppStrings.formatTime(log.timestamp)}',
                  style: const TextStyle(fontSize: 11, color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.onSurfaceVariant),
        ],
      ),
    );
  }

  String _subtitle(BuildContext context) {
    return switch (log.type) {
      FeedLogType.feed => log.amountMl != null ? '${log.amountMl} ml' : AppStrings.t(context, log.feedSide?.nameKey ?? 'feedSideBottle'),
      FeedLogType.sleep => log.sleepDuration != null ? _dur(log.sleepDuration!) : '',
      FeedLogType.diaper => log.diaperType != null ? AppStrings.t(context, log.diaperType!.nameKey) : '',
      FeedLogType.weight => log.weightKg != null ? '${log.weightKg} kg' : '',
    };
  }

  String _dur(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}
