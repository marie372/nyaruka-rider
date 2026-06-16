class WalletModel {
  final String id;
  final String userId;
  final int balance;
  final String cardLast4;
  final bool isActive;

  // Rewards
  final int points;
  final int rideCredits;
  final int vouchers;
  final String tier;

  const WalletModel({
    required this.id,
    required this.userId,
    required this.balance,
    required this.cardLast4,
    required this.isActive,
    this.points = 0,
    this.rideCredits = 0,
    this.vouchers = 0,
    this.tier = 'Standard',
  });

  factory WalletModel.fromJson(Map<String, dynamic> j) => WalletModel(
        id:          j['id'],
        userId:      j['user_id'],
        balance:     j['balance'] ?? 0,
        cardLast4:   j['card_last4'] ?? '0000',
        isActive:    j['is_active'] ?? true,
        points:      j['points'] ?? 0,
        rideCredits: j['ride_credits'] ?? 0,
        vouchers:    j['vouchers'] ?? 0,
        tier:        j['tier'] ?? 'Standard',
      );

  String get balanceFormatted {
    final s = balance.toString();
    final buf = StringBuffer('RWF ');
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String get maskedCard => '•••• •••• $cardLast4';
}

class TransactionModel {
  final String id;
  final String walletId;
  final String? tripId;
  final int amount;
  final String type; // credit | debit | gift_sent | gift_received | refund
  final String label;
  final String? description;
  final int balanceAfter;
  final DateTime createdAt;

  const TransactionModel({
    required this.id,
    required this.walletId,
    this.tripId,
    required this.amount,
    required this.type,
    required this.label,
    this.description,
    required this.balanceAfter,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> j) => TransactionModel(
        id:           j['id'],
        walletId:     j['wallet_id'],
        tripId:       j['trip_id'],
        amount:       j['amount'],
        type:         j['type'],
        label:        j['label'],
        description:  j['description'],
        balanceAfter: j['balance_after'],
        createdAt:    DateTime.parse(j['created_at']),
      );

  bool get isCredit => type == 'credit' || type == 'gift_received' || type == 'refund';
  bool get isDebit  => type == 'debit' || type == 'gift_sent';

  String get timeLabel {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}