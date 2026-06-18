class IapConstants {
  IapConstants._();

  static const String productPrefix = 'bn';

  static const String remoteConfigUrl = 'https://api2.blwsmartware.net/R219.json';

  static const Duration configTimeout = Duration(seconds: 10);

  static const List<String> coinPackIds = [
    'bn_pack_1',
    'bn_pack_2',
    'bn_pack_3',
    'bn_pack_4',
    'bn_pack_5',
    'bn_pack_6',
    'bn_pack_7',
    'bn_pack_8',
    'bn_pack_9',
    'bn_pack_10',
  ];

  static const String removeAdsProductId = 'bn_remove_ads';

  static List<String> get allProductIds => [...coinPackIds, removeAdsProductId];

  static const List<int> coinPackAmounts = [
    50, 100, 200, 350, 500, 750, 1000, 1500, 2200, 3000,
  ];

  static int coinsForProduct(String productId) {
    final index = coinPackIds.indexOf(productId);
    if (index < 0) return 0;
    return coinPackAmounts[index];
  }

  static bool isRemoveAdsProduct(String productId) => productId == removeAdsProductId;

  static const int freeHistoryDays = 14;
  static const int freeBabyLimit = 1;

  static const int dailyLoginReward = 10;
  static const int logFeedReward = 3;
  static const int maxLogFeedRewardsPerDay = 12;
  static const int logSleepReward = 3;
  static const int maxLogSleepRewardsPerDay = 8;
  static const int logDiaperReward = 2;
  static const int maxLogDiaperRewardsPerDay = 15;
  static const int logWeightReward = 5;
  static const int maxLogWeightRewardsPerDay = 2;
  static const int shareSummaryReward = 5;
  static const int maxShareRewardsPerDay = 3;
}
