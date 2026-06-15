enum RewardType { cash, coin, voucher, noReward }

class Reward {
  final String id;
  final RewardType type;
  final double? amount;
  final int? coins;
  final String? voucherCode;
  final String paymentMethod;
  final double paymentAmount;
  final DateTime paymentDate;
  bool isScratched;

  Reward({
    required this.id,
    required this.type,
    this.amount,
    this.coins,
    this.voucherCode,
    required this.paymentMethod,
    required this.paymentAmount,
    required this.paymentDate,
    this.isScratched = false,
  });

  String get displayTitle {
    switch (type) {
      case RewardType.cash:
        return '₹${amount!.toStringAsFixed(0)} Cashback';
      case RewardType.coin:
        return '$coins Gold Coin${coins! > 1 ? 's' : ''}';
      case RewardType.voucher:
        return '₹${amount!.toStringAsFixed(0)} Voucher';
      case RewardType.noReward:
        return 'Better Luck Next Time';
    }
  }

  String get displaySubtitle {
    switch (type) {
      case RewardType.cash:
        return 'Cash reward credited';
      case RewardType.coin:
        return 'Gold coins earned';
      case RewardType.voucher:
        return 'Shop voucher unlocked';
      case RewardType.noReward:
        return 'Try again on next payment';
    }
  }
}

final List<Reward> sampleRewards = [
  Reward(
    id: '1',
    type: RewardType.coin,
    coins: 1,
    paymentMethod: 'UPI',
    paymentAmount: 110,
    paymentDate: DateTime(2026, 5, 27),
  ),
  Reward(
    id: '2',
    type: RewardType.cash,
    amount: 50,
    paymentMethod: 'UPI',
    paymentAmount: 500,
    paymentDate: DateTime(2026, 5, 28),
  ),
  Reward(
    id: '3',
    type: RewardType.voucher,
    amount: 200,
    voucherCode: 'SHOP200',
    paymentMethod: 'Net Banking',
    paymentAmount: 2000,
    paymentDate: DateTime(2026, 5, 29),
  ),
  Reward(
    id: '4',
    type: RewardType.noReward,
    paymentMethod: 'UPI',
    paymentAmount: 75,
    paymentDate: DateTime(2026, 5, 30),
  ),
  Reward(
    id: '5',
    type: RewardType.cash,
    amount: 25,
    paymentMethod: 'UPI',
    paymentAmount: 250,
    paymentDate: DateTime(2026, 6, 1),
    isScratched: true,
  ),
  Reward(
    id: '6',
    type: RewardType.coin,
    coins: 3,
    paymentMethod: 'Card',
    paymentAmount: 1500,
    paymentDate: DateTime(2026, 6, 2),
    isScratched: true,
  ),
];
