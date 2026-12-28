enum TransactionType { expense, income, transfer }

class TransactionItem {
  const TransactionItem({
    required this.id,
    required this.code,
    required this.type,
    required this.amount,
    required this.title,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.walletId,
    this.toWalletId,
    required this.dateTime,
    this.note = '',
  });

  final String id;
  final String code;
  final TransactionType type;
  final int amount;
  final String title;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String walletId;
  final String? toWalletId;
  final DateTime dateTime;
  final String note;

  TransactionItem copyWith({
    String? id,
    String? code,
    TransactionType? type,
    int? amount,
    String? title,
    String? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? walletId,
    String? toWalletId,
    DateTime? dateTime,
    String? note,
  }) {
    return TransactionItem(
      id: id ?? this.id,
      code: code ?? this.code,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      title: title ?? this.title,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      walletId: walletId ?? this.walletId,
      toWalletId: toWalletId ?? this.toWalletId,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'type': type.name,
        'amount': amount,
        'title': title,
        'categoryId': categoryId,
        'categoryName': categoryName,
        'categoryIcon': categoryIcon,
        'walletId': walletId,
        'toWalletId': toWalletId,
        'dateTime': dateTime.toIso8601String(),
        'note': note,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'] as String? ?? 'tx_0',
      code: json['code'] as String? ?? '#ORD-0001',
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? 'Transaksi',
      categoryId: json['categoryId'] as String? ?? 'makan',
      categoryName: json['categoryName'] as String? ?? 'Makan',
      categoryIcon: json['categoryIcon'] as String? ?? 'restaurant',
      walletId: json['walletId'] as String? ?? 'dompet',
      toWalletId: json['toWalletId'] as String?,
      dateTime: DateTime.tryParse(json['dateTime'] as String? ?? '') ??
          DateTime.now(),
      note: json['note'] as String? ?? '',
    );
  }
}
