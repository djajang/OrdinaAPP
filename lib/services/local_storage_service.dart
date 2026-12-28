import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';
import '../models/todo_item.dart';
import '../models/transaction_item.dart';
import '../models/user_profile.dart';
import '../models/wallet_account.dart';
import '../utils/category_catalog.dart';

class LocalSnapshot {
  const LocalSnapshot({
    required this.profile,
    required this.wallets,
    required this.transactions,
    required this.todos,
    required this.notifications,
    required this.customCategories,
  });

  final UserProfile profile;
  final List<WalletAccount> wallets;
  final List<TransactionItem> transactions;
  final List<TodoItem> todos;
  final List<AppNotification> notifications;
  final List<CategoryItem> customCategories;
}

class LocalStorageService {
  // Bumped to v2 so fresh installs & updates start from clean empty state.
  static const _kProfile = 'ordina_profile_v2';
  static const _kWallets = 'ordina_wallets_v2';
  static const _kTransactions = 'ordina_transactions_v2';
  static const _kTodos = 'ordina_todos_v2';
  static const _kNotifications = 'ordina_notifications_v2';
  static const _kCustomCategories = 'ordina_custom_categories_v2';
  static const _kInitialized = 'ordina_initialized_v2';

  Future<LocalSnapshot> loadOrSeed() async {
    final prefs = await SharedPreferences.getInstance();
    final initialized = prefs.getBool(_kInitialized) ?? false;
    if (!initialized) {
      final initial = createInitialData();
      await saveAll(initial);
      await prefs.setBool(_kInitialized, true);
      return initial;
    }

    final profileRaw = prefs.getString(_kProfile);
    final walletsRaw = prefs.getString(_kWallets);
    final txRaw = prefs.getString(_kTransactions);
    final todosRaw = prefs.getString(_kTodos);
    final notifRaw = prefs.getString(_kNotifications);
    final catRaw = prefs.getString(_kCustomCategories);

    final fallback = createInitialData();

    return LocalSnapshot(
      profile: profileRaw != null
          ? UserProfile.fromJson(jsonDecode(profileRaw) as Map<String, dynamic>)
          : fallback.profile,
      wallets: walletsRaw != null
          ? (jsonDecode(walletsRaw) as List<dynamic>)
              .map((e) => WalletAccount.fromJson(e as Map<String, dynamic>))
              .toList()
          : fallback.wallets,
      transactions: txRaw != null
          ? (jsonDecode(txRaw) as List<dynamic>)
              .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      todos: todosRaw != null
          ? (jsonDecode(todosRaw) as List<dynamic>)
              .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      notifications: notifRaw != null
          ? (jsonDecode(notifRaw) as List<dynamic>)
              .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
      customCategories: catRaw != null
          ? (jsonDecode(catRaw) as List<dynamic>)
              .map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
              .toList()
          : const [],
    );
  }

  Future<void> saveAll(LocalSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      prefs.setString(_kProfile, jsonEncode(snapshot.profile.toJson())),
      prefs.setString(
        _kWallets,
        jsonEncode(snapshot.wallets.map((w) => w.toJson()).toList()),
      ),
      prefs.setString(
        _kTransactions,
        jsonEncode(snapshot.transactions.map((t) => t.toJson()).toList()),
      ),
      prefs.setString(
        _kTodos,
        jsonEncode(snapshot.todos.map((t) => t.toJson()).toList()),
      ),
      prefs.setString(
        _kNotifications,
        jsonEncode(snapshot.notifications.map((n) => n.toJson()).toList()),
      ),
      prefs.setString(
        _kCustomCategories,
        jsonEncode(snapshot.customCategories.map((c) => c.toJson()).toList()),
      ),
      prefs.setBool(_kInitialized, true),
    ]);
  }

  /// Clean empty initial state for first-time installation:
  /// Rp 0 balance, 0 transactions, 0 todos, 0 notifications, with 1 default
  /// empty wallet (`Dompet Utama` = Rp 0) ready to record right away.
  static LocalSnapshot createInitialData() {
    const profile = UserProfile(
      fullName: 'Pengguna Ordina',
      nickname: 'Kamu',
      email: 'Belum masuk akun',
      initials: 'OR',
      monthlyBudget: 0,
      budgetAlert80: true,
      notificationsEnabled: true,
      soundAndVibrate: true,
      dailySummaryTime: '07:30',
      hasSeenOnboarding: false,
      seenTours: {},
    );

    const wallets = <WalletAccount>[
      WalletAccount(
        id: 'dompet',
        name: 'Dompet Utama',
        subtitle: 'Uang Tunai',
        type: WalletType.cash,
        balance: 0,
        accent: WalletAccent.teal,
      ),
    ];

    return const LocalSnapshot(
      profile: profile,
      wallets: wallets,
      transactions: [],
      todos: [],
      notifications: [],
      customCategories: [],
    );
  }
}
