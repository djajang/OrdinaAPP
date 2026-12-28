import 'package:material_ui/material_ui.dart';
import '../theme/ordina_theme.dart';

enum WalletType { cash, bank, ewallet }

enum WalletAccent { indigo, teal, amber }

class WalletAccount {
  const WalletAccount({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.type,
    required this.balance,
    required this.accent,
  });

  final String id;
  final String name;
  final String subtitle;
  final WalletType type;
  final int balance;
  final WalletAccent accent;

  IconData get icon {
    switch (type) {
      case WalletType.cash:
        return Icons.wallet_outlined;
      case WalletType.bank:
        return Icons.account_balance_outlined;
      case WalletType.ewallet:
        return Icons.smartphone_outlined;
    }
  }

  String get typeLabel {
    switch (type) {
      case WalletType.cash:
        return 'Tunai';
      case WalletType.bank:
        return 'Bank';
      case WalletType.ewallet:
        return 'E-Wallet';
    }
  }

  (Color bg, Color fg) get accentColors {
    switch (accent) {
      case WalletAccent.indigo:
        return (OrdinaColors.primaryTint, OrdinaColors.primary);
      case WalletAccent.teal:
        return (OrdinaColors.secondaryTint, OrdinaColors.secondary);
      case WalletAccent.amber:
        return (OrdinaColors.tertiaryTint, OrdinaColors.tertiary);
    }
  }

  WalletAccount copyWith({
    String? id,
    String? name,
    String? subtitle,
    WalletType? type,
    int? balance,
    WalletAccent? accent,
  }) {
    return WalletAccount(
      id: id ?? this.id,
      name: name ?? this.name,
      subtitle: subtitle ?? this.subtitle,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      accent: accent ?? this.accent,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'subtitle': subtitle,
        'type': type.name,
        'balance': balance,
        'accent': accent.name,
      };

  factory WalletAccount.fromJson(Map<String, dynamic> json) {
    return WalletAccount(
      id: json['id'] as String? ?? 'wallet_1',
      name: json['name'] as String? ?? 'Dompet Utama',
      subtitle: json['subtitle'] as String? ?? 'Uang Tunai',
      type: WalletType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WalletType.cash,
      ),
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      accent: WalletAccent.values.firstWhere(
        (e) => e.name == json['accent'],
        orElse: () => WalletAccent.teal,
      ),
    );
  }
}
