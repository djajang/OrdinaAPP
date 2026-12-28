import 'package:alarm/alarm.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../models/todo_item.dart';
import '../models/transaction_item.dart';
import '../models/user_profile.dart';
import '../models/wallet_account.dart';
import '../services/alarm_service.dart';
import '../services/firebase_service.dart';
import '../services/local_storage_service.dart';
import '../utils/category_catalog.dart';
import '../utils/formatters.dart';

class CategorySpending {
  const CategorySpending({
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.percentage,
  });

  final String categoryId;
  final String categoryName;
  final int amount;
  final double percentage;
}

class OrdinaStore extends ChangeNotifier {
  OrdinaStore({
    LocalStorageService? storage,
    AlarmService? alarmService,
    FirebaseService? firebaseService,
  })  : _storage = storage ?? LocalStorageService(),
        _alarmService = alarmService ?? AlarmService.instance,
        _firebaseService = firebaseService ?? FirebaseService.instance;

  final LocalStorageService _storage;
  final AlarmService _alarmService;
  final FirebaseService _firebaseService;

  bool _isLoaded = false;
  bool _isSyncing = false;
  UserProfile _profile = LocalStorageService.createInitialData().profile;
  List<WalletAccount> _wallets = [];
  List<TransactionItem> _transactions = [];
  List<TodoItem> _todos = [];
  List<AppNotification> _notifications = [];
  List<CategoryItem> _customCategories = [];

  bool get isLoaded => _isLoaded;
  bool get isSyncing => _isSyncing;
  bool get isFirebaseReady => _firebaseService.isReady;
  UserProfile get profile => _profile;
  List<WalletAccount> get wallets => List.unmodifiable(_wallets);
  List<TransactionItem> get transactions => List.unmodifiable(_transactions);
  List<TodoItem> get todos => List.unmodifiable(_todos);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<CategoryItem> get customCategories => List.unmodifiable(_customCategories);

  int get totalBalance => _wallets.fold(0, (sum, w) => sum + w.balance);

  int get monthlyIncome {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.type == TransactionType.income &&
            t.dateTime.year == now.year &&
            t.dateTime.month == now.month)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int get monthlyExpense {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.type == TransactionType.expense &&
            t.dateTime.year == now.year &&
            t.dateTime.month == now.month)
        .fold(0, (sum, t) => sum + t.amount);
  }

  double get budgetUsageRatio {
    if (_profile.monthlyBudget <= 0) return 0;
    return (monthlyExpense / _profile.monthlyBudget).clamp(0.0, 1.0);
  }

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  List<TodoItem> get todayTodos {
    final now = DateTime.now();
    return _todos.where((t) {
      if (t.isRecurring) return false;
      return t.scheduledAt.year == now.year &&
          t.scheduledAt.month == now.month &&
          t.scheduledAt.day == now.day;
    }).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
  }

  List<TodoItem> get recurringTodos =>
      _todos.where((t) => t.isRecurring).toList()
        ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

  int get todayDoneCount => todayTodos.where((t) => t.isDone).length;

  double get todayProgress {
    final total = todayTodos.length;
    if (total == 0) return 0;
    return todayDoneCount / total;
  }

  List<CategorySpending> get topExpenseCategories {
    final now = DateTime.now();
    final expenses = _transactions.where((t) =>
        t.type == TransactionType.expense &&
        t.dateTime.year == now.year &&
        t.dateTime.month == now.month);

    final total = expenses.fold<int>(0, (sum, t) => sum + t.amount);
    if (total == 0) return const [];

    final Map<String, ({String name, int amount})> grouped = {};
    for (final tx in expenses) {
      final existing = grouped[tx.categoryId];
      grouped[tx.categoryId] = (
        name: existing?.name ?? tx.categoryName,
        amount: (existing?.amount ?? 0) + tx.amount,
      );
    }

    final list = grouped.entries
        .map(
          (e) => CategorySpending(
            categoryId: e.key,
            categoryName: e.value.name,
            amount: e.value.amount,
            percentage: e.value.amount / total,
          ),
        )
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));

    return list.take(3).toList();
  }

  List<CategoryItem> expenseCategories() => [
        ...CategoryCatalog.defaultExpenseCategories,
        ..._customCategories.where((c) => !c.isIncome),
      ];

  List<CategoryItem> incomeCategories() => [
        ...CategoryCatalog.defaultIncomeCategories,
        ..._customCategories.where((c) => c.isIncome),
      ];

  WalletAccount? walletById(String? id) {
    if (id == null) return null;
    for (final w in _wallets) {
      if (w.id == id) return w;
    }
    return null;
  }

  TodoItem? todoById(String? id) {
    if (id == null) return null;
    for (final t in _todos) {
      if (t.id == id) return t;
    }
    return null;
  }

  TodoItem? todoByAlarmId(int alarmId) {
    for (final t in _todos) {
      if (t.alarmId == alarmId) return t;
    }
    return null;
  }

  TransactionItem? transactionById(String? id) {
    if (id == null) return null;
    for (final t in _transactions) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<void> init() async {
    await _firebaseService.initialize();
    await _alarmService.init();

    final snapshot = await _storage.loadOrSeed();
    _profile = snapshot.profile;
    _wallets = [...snapshot.wallets];
    _transactions = [...snapshot.transactions]
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    _todos = [...snapshot.todos];
    _notifications = [...snapshot.notifications]
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _customCategories = [...snapshot.customCategories];

    // If already signed in with Firebase, pull latest cloud data silently
    final fbUser = _firebaseService.currentFirebaseUser;
    if (fbUser != null) {
      _profile = _profile.copyWith(
        uid: fbUser.uid,
        isSignedIn: true,
        email: fbUser.email ?? _profile.email,
        fullName: (fbUser.displayName?.isNotEmpty ?? false)
            ? fbUser.displayName
            : _profile.fullName,
      );
      await _pullFromCloudIfAvailable(fbUser.uid);
    }

    _isLoaded = true;
    notifyListeners();

    await _alarmService.syncAllAlarms(
      _todos,
      soundAndVibrate: _profile.soundAndVibrate,
      notificationsEnabled: _profile.notificationsEnabled,
    );
  }

  Future<void> completeOnboarding({bool markSignedIn = true}) async {
    _profile = _profile.copyWith(
      hasSeenOnboarding: true,
      isSignedIn: markSignedIn ? true : _profile.isSignedIn,
    );
    await _persist();
    notifyListeners();
  }

  bool shouldShowTour(String tourId) => !_profile.seenTours.contains(tourId);

  Future<void> markTourSeen(String tourId) async {
    if (_profile.seenTours.contains(tourId)) return;
    _profile = _profile.copyWith(
      seenTours: {..._profile.seenTours, tourId},
    );
    await _persist();
    notifyListeners();
  }

  Future<void> resetAllTours() async {
    _profile = _profile.copyWith(seenTours: const {});
    await _persist();
    notifyListeners();
  }

  Future<void> completeTour() => markTourSeen('beranda');

  Future<void> resetTour() => resetAllTours();

  Future<AuthResult> signInWithGoogle() async {
    final result = await _firebaseService.signInWithGoogle();
    if (result.success) {
      final fullName = result.displayName ?? _profile.fullName;
      final nickname = fullName.split(' ').first;
      _profile = _profile.copyWith(
        uid: result.uid ?? _profile.uid,
        fullName: fullName,
        nickname: nickname,
        email: result.email ?? _profile.email,
        initials: _deriveInitials(fullName),
        photoUrl: result.photoUrl,
        isSignedIn: true,
        isGoogleAccount: true,
        hasSeenOnboarding: true,
      );
      if (result.uid != null) {
        final pulled = await _pullFromCloudIfAvailable(result.uid!);
        if (!pulled) {
          await syncToCloud();
        }
      }
      await _persist();
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> signInWithEmail(String email, String password) async {
    final result = await _firebaseService.signInWithEmail(email, password);
    if (result.success) {
      final fullName = result.displayName ?? _profile.fullName;
      _profile = _profile.copyWith(
        uid: result.uid ?? _profile.uid,
        fullName: fullName,
        nickname: fullName.split(' ').first,
        email: result.email ?? email,
        initials: _deriveInitials(fullName),
        isSignedIn: true,
        hasSeenOnboarding: true,
      );
      if (result.uid != null) {
        await _pullFromCloudIfAvailable(result.uid!);
      }
      await _persist();
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> registerWithEmail(
    String name,
    String email,
    String password,
  ) async {
    final result = await _firebaseService.registerWithEmail(name, email, password);
    if (result.success) {
      _profile = _profile.copyWith(
        uid: result.uid ?? _profile.uid,
        fullName: name.trim(),
        nickname: name.trim().split(' ').first,
        email: email.trim(),
        initials: _deriveInitials(name),
        isSignedIn: true,
        hasSeenOnboarding: true,
      );
      await _persist();
      await syncToCloud();
      notifyListeners();
    }
    return result;
  }

  Future<String> sendPasswordReset(String email) {
    return _firebaseService.sendPasswordReset(email);
  }

  Future<void> signOut() async {
    await _firebaseService.signOut();
    _profile = _profile.copyWith(
      isSignedIn: false,
      isGoogleAccount: false,
    );
    await _persist();
    notifyListeners();
  }

  Future<void> updateProfile({
    required String fullName,
    required String nickname,
    required String email,
    required String initials,
  }) async {
    _profile = _profile.copyWith(
      fullName: fullName.trim(),
      nickname: nickname.trim(),
      email: email.trim(),
      initials: initials.trim().toUpperCase(),
    );
    await _persistAndSync();
    notifyListeners();
  }

  Future<void> updateSettings({
    String? currencyCode,
    int? monthlyBudget,
    bool? budgetAlert80,
    bool? notificationsEnabled,
    bool? soundAndVibrate,
    String? dailySummaryTime,
    ThemeMode? themeMode,
  }) async {
    _profile = _profile.copyWith(
      currencyCode: currencyCode,
      monthlyBudget: monthlyBudget,
      budgetAlert80: budgetAlert80,
      notificationsEnabled: notificationsEnabled,
      soundAndVibrate: soundAndVibrate,
      dailySummaryTime: dailySummaryTime,
      themeMode: themeMode,
    );
    await _persistAndSync();
    notifyListeners();

    if (notificationsEnabled != null || soundAndVibrate != null) {
      await _alarmService.syncAllAlarms(
        _todos,
        soundAndVibrate: _profile.soundAndVibrate,
        notificationsEnabled: _profile.notificationsEnabled,
      );
    }
  }

  Future<String> syncToCloud() async {
    _isSyncing = true;
    notifyListeners();

    bool cloudOk = false;
    final uid = _profile.uid ?? _firebaseService.currentFirebaseUser?.uid;
    if (_firebaseService.isReady && uid != null) {
      cloudOk = await _firebaseService.pushSnapshotToCloud(
        uid: uid,
        profile: _profile,
        wallets: _wallets,
        transactions: _transactions,
        todos: _todos,
        customCategories: _customCategories,
        notifications: _notifications,
      );
    }

    _profile = _profile.copyWith(lastBackupAt: DateTime.now());
    await _persist();
    _isSyncing = false;
    notifyListeners();

    if (cloudOk) {
      return 'Data berhasil dicadangkan ke Firebase Cloud!';
    }
    return 'Cadangan lokal tersimpan. Sambungkan Firebase untuk sinkronisasi cloud.';
  }

  // --- TRANSACTIONS ---

  Future<void> saveTransaction(TransactionItem item, {bool isEdit = false}) async {
    if (isEdit) {
      final idx = _transactions.indexWhere((t) => t.id == item.id);
      if (idx != -1) {
        _applyWalletBalanceEffect(_transactions[idx], revert: true);
        _transactions[idx] = item;
        _applyWalletBalanceEffect(item, revert: false);
      }
    } else {
      _transactions.insert(0, item);
      _applyWalletBalanceEffect(item, revert: false);
      _checkBudgetThreshold(item);
    }

    _transactions.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    await _persistAndSync();
    notifyListeners();
  }

  Future<void> deleteTransaction(String id) async {
    final idx = _transactions.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final removed = _transactions.removeAt(idx);
    _applyWalletBalanceEffect(removed, revert: true);
    await _persistAndSync();
    notifyListeners();
  }

  void _applyWalletBalanceEffect(TransactionItem tx, {required bool revert}) {
    final sign = revert ? -1 : 1;
    if (tx.type == TransactionType.expense) {
      _adjustWallet(tx.walletId, -tx.amount * sign);
    } else if (tx.type == TransactionType.income) {
      _adjustWallet(tx.walletId, tx.amount * sign);
    } else if (tx.type == TransactionType.transfer) {
      _adjustWallet(tx.walletId, -tx.amount * sign);
      if (tx.toWalletId != null) {
        _adjustWallet(tx.toWalletId!, tx.amount * sign);
      }
    }
  }

  void _adjustWallet(String walletId, int delta) {
    final idx = _wallets.indexWhere((w) => w.id == walletId);
    if (idx == -1) return;
    _wallets[idx] = _wallets[idx].copyWith(balance: _wallets[idx].balance + delta);
  }

  void _checkBudgetThreshold(TransactionItem tx) {
    if (tx.type != TransactionType.expense || !_profile.budgetAlert80) return;
    if (budgetUsageRatio >= 0.8) {
      final pct = (budgetUsageRatio * 100).round();
      _notifications.insert(
        0,
        AppNotification(
          id: 'notif_budget_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Anggaran bulanan mencapai $pct%',
          body:
              'Pengeluaran bulan ini ${OrdinaFormatters.formatRupiah(monthlyExpense)} dari batas ${OrdinaFormatters.formatRupiah(_profile.monthlyBudget)}',
          timestamp: DateTime.now(),
          category: NotificationCategory.finance,
          isRead: false,
          iconKey: 'wallet',
        ),
      );
    }
  }

  // --- CUSTOM CATEGORIES ---

  Future<CategoryItem> addCustomCategory({
    required String name,
    required String iconKey,
    required bool isIncome,
  }) async {
    final item = CategoryItem(
      id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      iconKey: iconKey,
      isIncome: isIncome,
      isExtra: true,
    );
    _customCategories.add(item);
    await _persistAndSync();
    notifyListeners();
    return item;
  }

  // --- WALLETS ---

  Future<void> saveWallet(WalletAccount wallet, {bool isEdit = false}) async {
    if (isEdit) {
      final idx = _wallets.indexWhere((w) => w.id == wallet.id);
      if (idx != -1) {
        _wallets[idx] = wallet;
      }
    } else {
      _wallets.add(wallet);
    }
    await _persistAndSync();
    notifyListeners();
  }

  Future<void> deleteWallet(String id) async {
    _wallets.removeWhere((w) => w.id == id);
    await _persistAndSync();
    notifyListeners();
  }

  // --- TODOS & ALARMS ---

  int nextAlarmId() {
    var maxId = 1000;
    for (final t in _todos) {
      if (t.alarmId > maxId) maxId = t.alarmId;
    }
    return maxId + 1;
  }

  Future<void> saveTodo(TodoItem todo, {bool isEdit = false}) async {
    if (isEdit) {
      final idx = _todos.indexWhere((t) => t.id == todo.id);
      if (idx != -1) {
        _todos[idx] = todo;
      }
    } else {
      _todos.insert(0, todo);
      if (todo.hasReminder) {
        _notifications.insert(
          0,
          AppNotification(
            id: 'notif_todo_${DateTime.now().millisecondsSinceEpoch}',
            title: todo.title,
            body: todo.isAlarmMode
                ? 'Alarm dijadwalkan pukul ${OrdinaFormatters.formatTime(todo.scheduledAt)}'
                : 'Pengingat dijadwalkan pukul ${OrdinaFormatters.formatTime(todo.scheduledAt)}',
            timestamp: DateTime.now(),
            category: NotificationCategory.todo,
            isRead: false,
            iconKey: todo.isRecurring ? 'event_repeat' : 'alarm',
            targetId: todo.id,
          ),
        );
      }
    }

    await _alarmService.requestPermissions();
    await _alarmService.scheduleForTodo(
      todo,
      soundAndVibrate: _profile.soundAndVibrate,
      notificationsEnabled: _profile.notificationsEnabled,
    );

    await _persistAndSync();
    notifyListeners();
  }

  Future<void> toggleTodoDone(String id) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final current = _todos[idx];
    final nextDone = !current.isDone;
    final updated = current.copyWith(
      isDone: nextDone,
      completedAt: nextDone ? DateTime.now() : null,
    );
    _todos[idx] = updated;

    if (nextDone) {
      await _alarmService.cancelAlarm(updated.alarmId);
    } else {
      await _alarmService.scheduleForTodo(
        updated,
        soundAndVibrate: _profile.soundAndVibrate,
        notificationsEnabled: _profile.notificationsEnabled,
      );
    }

    await _persistAndSync();
    notifyListeners();
  }

  Future<void> deleteTodo(String id) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx == -1) return;
    final removed = _todos.removeAt(idx);
    await _alarmService.cancelAlarm(removed.alarmId);
    await _persistAndSync();
    notifyListeners();
  }

  Future<bool> triggerTestAlarm({TodoItem? todo}) async {
    return _alarmService.scheduleTestAlarm(
      alarmId: 9999,
      title: todo?.title ?? 'Uji Alarm OrdinaApp',
      body: todo?.note.isNotEmpty == true
          ? todo!.note
          : 'Pengingat alarm aktif! Ketuk untuk membuka OrdinaApp.',
      soundAndVibrate: _profile.soundAndVibrate,
      delay: const Duration(seconds: 5),
      todoId: todo?.id,
    );
  }

  Future<void> dismissRingingAlarm(AlarmSettings settings, {bool markDone = false}) async {
    await _alarmService.cancelAlarm(settings.id);
    if (settings.id == 9999 && !markDone) return;
    final todo = todoById(settings.payload) ?? todoByAlarmId(settings.id);
    if (todo != null) {
      if (todo.isRecurring && settings.id != 9999) {
        // Re-arm for the next recurring occurrence
        await _alarmService.scheduleForTodo(
          todo.copyWith(isDone: false),
          soundAndVibrate: _profile.soundAndVibrate,
          notificationsEnabled: _profile.notificationsEnabled,
        );
      } else if (markDone && !todo.isDone) {
        await toggleTodoDone(todo.id);
      }
    }
  }

  Future<void> snoozeRingingAlarm(AlarmSettings settings) async {
    await _alarmService.snoozeAlarm(settings, duration: const Duration(minutes: 5));
  }

  // --- NOTIFICATIONS ---

  Future<void> markAllNotificationsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    await _persistAndSync();
    notifyListeners();
  }

  Future<void> markNotificationRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    await _persistAndSync();
    notifyListeners();
  }

  // --- PERSISTENCE HELPERS ---

  Future<void> _persist() async {
    await _storage.saveAll(
      LocalSnapshot(
        profile: _profile,
        wallets: _wallets,
        transactions: _transactions,
        todos: _todos,
        notifications: _notifications,
        customCategories: _customCategories,
      ),
    );
  }

  Future<void> _persistAndSync() async {
    await _persist();
    final uid = _profile.uid ?? _firebaseService.currentFirebaseUser?.uid;
    if (_firebaseService.isReady && uid != null) {
      // Fire-and-forget cloud sync so UI remains instant
      _firebaseService.pushSnapshotToCloud(
        uid: uid,
        profile: _profile,
        wallets: _wallets,
        transactions: _transactions,
        todos: _todos,
        customCategories: _customCategories,
        notifications: _notifications,
      );
    }
  }

  Future<bool> _pullFromCloudIfAvailable(String uid) async {
    final data = await _firebaseService.pullSnapshotFromCloud(uid);
    if (data == null) return false;

    if (data['profile'] is Map<String, dynamic>) {
      _profile = UserProfile.fromJson(data['profile'] as Map<String, dynamic>)
          .copyWith(uid: uid, isSignedIn: true, hasSeenOnboarding: true);
    }
    if (data['wallets'] is List) {
      _wallets = (data['wallets'] as List)
          .map((e) => WalletAccount.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (data['transactions'] is List) {
      _transactions = (data['transactions'] as List)
          .map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
    }
    if (data['todos'] is List) {
      _todos = (data['todos'] as List)
          .map((e) => TodoItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (data['customCategories'] is List) {
      _customCategories = (data['customCategories'] as List)
          .map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    if (data['notifications'] is List) {
      _notifications = (data['notifications'] as List)
          .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }
    await _persist();
    return true;
  }

  String _deriveInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'OR';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
