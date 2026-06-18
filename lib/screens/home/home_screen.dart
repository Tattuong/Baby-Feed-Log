import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/feed_log.dart';
import '../../providers/feed_provider.dart';
import '../../providers/shop_provider.dart';
import '../../widgets/ad_banner_placeholder.dart';
import '../../widgets/app_ui.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import 'add_log_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedProvider>();
    final shop = context.watch<ShopProvider>();
    final baby = feed.activeBaby;
    final today = feed.todayLogs(baby.id);

    return AppPageScaffold(
      title: AppStrings.t(context, 'homeTitle'),
      subtitle: AppStrings.t(context, 'homeSubtitle', {'name': baby.name}),
      actions: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: CoinBalanceChip(onTap: () => CoinPurchaseSheet.show(context)),
        ),
      ],
      children: [
        _SummaryRow(babyId: baby.id),
        const SizedBox(height: 20),
        Text(AppStrings.t(context, 'quickLog'), style: AppTypography.labelBold(color: AppColors.onSurfaceVariant)),
        const SizedBox(height: 12),
        _QuickLogGrid(onType: (type) => _openLog(context, type)),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Text(AppStrings.t(context, 'todayTimeline'), style: AppTypography.labelBold(color: AppColors.onSurfaceVariant)),
            ),
            if (shop.hasWeightChart)
              TextButton.icon(
                onPressed: () => _showWeightChart(context),
                icon: const Icon(Icons.show_chart_rounded, size: 18),
                label: Text(AppStrings.t(context, 'weightChart')),
              ),
          ],
        ),
        const SizedBox(height: 8),
        if (today.isEmpty)
          AppEmptyState(
            icon: Icons.baby_changing_station_outlined,
            message: AppStrings.t(context, 'homeEmpty'),
          )
        else
          ...today.map((log) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _LogTile(log: log, onTap: () => _openLog(context, log.type, existing: log)),
              )),
      ],
    );
  }

  Future<void> _openLog(BuildContext context, FeedLogType type, {FeedLog? existing}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddLogScreen(type: type, existing: existing)),
    );
  }

  void _showWeightChart(BuildContext context) {
    final feed = context.read<FeedProvider>();
    final weights = feed.weightLogs(feed.activeBabyId);
    if (weights.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.t(context, 'noLogYet'))),
      );
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Container(
          height: MediaQuery.of(ctx).size.height * 0.45,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(AppStrings.t(context, 'weightChart'), style: AppTypography.titleLarge()),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.separated(
                  itemCount: weights.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final w = weights[i];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: FeedLogType.weight.color.withValues(alpha: 0.15),
                        child: Icon(Icons.monitor_weight_rounded, color: FeedLogType.weight.color, size: 20),
                      ),
                      title: Text('${w.weightKg} kg'),
                      subtitle: Text(AppStrings.formatDate(w.timestamp)),
                      trailing: Text(AppStrings.formatTime(w.timestamp)),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String babyId;

  const _SummaryRow({required this.babyId});

  @override
  Widget build(BuildContext context) {
    final feed = context.watch<FeedProvider>();

    return Row(
      children: FeedLogType.values.map((type) {
        final last = feed.lastLog(babyId, type);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AppGlassCard(
              padding: const EdgeInsets.all(12),
              radius: 16,
              child: Column(
                children: [
                  Icon(type.icon, color: type.color, size: 22),
                  const SizedBox(height: 6),
                  Text(
                    switch (type) {
                      FeedLogType.feed => AppStrings.t(context, 'lastFeed'),
                      FeedLogType.sleep => AppStrings.t(context, 'lastSleep'),
                      FeedLogType.diaper => AppStrings.t(context, 'lastDiaper'),
                      FeedLogType.weight => AppStrings.t(context, 'lastWeight'),
                    },
                    style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    last != null ? AppStrings.timeAgo(context, last.timestamp) : AppStrings.t(context, 'noLogYet'),
                    style: AppTypography.labelBold(size: 10),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _QuickLogGrid extends StatelessWidget {
  final ValueChanged<FeedLogType> onType;

  const _QuickLogGrid({required this.onType});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: FeedLogType.values.map((type) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onType(type),
                borderRadius: BorderRadius.circular(20),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [type.color, type.color.withValues(alpha: 0.75)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: type.color.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 6)),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        Icon(type.icon, color: Colors.white, size: 28),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.t(context, type.nameKey),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 11),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _LogTile extends StatelessWidget {
  final FeedLog log;
  final VoidCallback onTap;

  const _LogTile({required this.log, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final skin = shop.activeCardStyle;

    return AppGlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: skin.borderRadius,
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: log.type.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: skin.borderWidth > 0 ? Border.all(color: skin.borderColor.withValues(alpha: 0.3)) : null,
            ),
            child: Icon(log.type.icon, color: log.type.color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.t(context, log.type.nameKey), style: AppTypography.labelBold(size: 14)),
                const SizedBox(height: 2),
                Text(_detail(context), style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
          Text(AppStrings.formatTime(log.timestamp), style: AppTypography.labelBold(size: 13, color: AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }

  String _detail(BuildContext context) {
    return switch (log.type) {
      FeedLogType.feed => log.amountMl != null ? '${log.amountMl} ml' : AppStrings.t(context, log.feedSide?.nameKey ?? 'feedSideBottle'),
      FeedLogType.sleep => log.sleepDuration != null ? _formatDuration(log.sleepDuration!) : AppStrings.formatTime(log.timestamp),
      FeedLogType.diaper => log.diaperType != null ? AppStrings.t(context, log.diaperType!.nameKey) : '',
      FeedLogType.weight => log.weightKg != null ? '${log.weightKg} kg' : '',
    };
  }

  String _formatDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    if (h > 0) return '${h}h ${m}m';
    return '${m}m';
  }
}

Future<void> shareTodaySummary(BuildContext context) async {
  final feed = context.read<FeedProvider>();
  final shop = context.read<ShopProvider>();
  final text = feed.exportToday((key) => AppStrings.t(context, key), feed.activeBabyId);
  if (text.isEmpty) return;
  final branded = shop.hasNoWatermark
      ? text
      : '$text\n\n${AppStrings.t(context, 'shareTodayBranded')}';
  await Share.share(branded);
  await shop.rewardForShare();
}

Future<FeedLog> saveLog(BuildContext context, FeedLog log, {bool isNew = true}) async {
  final feed = context.read<FeedProvider>();
  final shop = context.read<ShopProvider>();
  if (isNew) {
    await feed.addLog(log);
    await shop.rewardForLog(log.type);
  } else {
    await feed.updateLog(log);
  }
  return log;
}

FeedLog newLog(FeedLogType type, String babyId) => FeedLog(
      id: const Uuid().v4(),
      type: type,
      timestamp: DateTime.now(),
      babyId: babyId,
    );
