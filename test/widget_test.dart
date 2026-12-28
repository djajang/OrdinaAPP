import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ordina_app/app.dart';
import 'package:ordina_app/models/todo_item.dart';
import 'package:ordina_app/models/transaction_item.dart';
import 'package:ordina_app/models/wallet_account.dart';
import 'package:ordina_app/services/alarm_service.dart';
import 'package:ordina_app/state/ordina_store.dart';
import 'package:ordina_app/utils/formatters.dart';
import 'package:ordina_app/widgets/ordina_tour_overlay.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
    AlarmService.instance.platformAlarmsEnabled = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('OrdinaFormatters', () {
    test('formats Rupiah and compact Rupiah accurately', () {
      expect(OrdinaFormatters.formatRupiah(4850000), 'Rp 4.850.000');
      expect(OrdinaFormatters.formatRupiah(0), 'Rp 0');
      expect(
        OrdinaFormatters.formatCompactRupiah(6500000, withSign: true),
        '+Rp 6,5 jt',
      );
      expect(
        OrdinaFormatters.formatCompactRupiah(-1650000, withSign: true),
        '-Rp 1,65 jt',
      );
      expect(OrdinaFormatters.parseRupiahInput('Rp 3.000.000'), 3000000);
    });
  });

  group('AlarmService.computeNextTrigger', () {
    test('computes next weekly trigger across multiple weekdays', () {
      final now = DateTime(2026, 12, 7, 18, 0);
      final todo = TodoItem(
        id: 't1',
        alarmId: 2001,
        title: 'Olahraga Sore',
        hasReminder: true,
        isAlarmMode: true,
        scheduledAt: DateTime(2026, 12, 7, 17, 30),
        recurrence: TodoRecurrence.weekly,
        weekdays: const [1, 4],
        createdAt: now,
      );

      final next = AlarmService.computeNextTrigger(todo, now: now);
      expect(next, DateTime(2026, 12, 10, 17, 30));
    });

    test('computes next monthly trigger', () {
      final now = DateTime(2026, 12, 12, 10, 0);
      final todo = TodoItem(
        id: 't2',
        alarmId: 2002,
        title: 'Bayar Listrik',
        hasReminder: true,
        isAlarmMode: true,
        scheduledAt: DateTime(2026, 12, 10, 9, 0),
        recurrence: TodoRecurrence.monthly,
        createdAt: now,
      );

      final next = AlarmService.computeNextTrigger(todo, now: now);
      expect(next, DateTime(2027, 1, 10, 9, 0));
    });

    test('computes next custom every-4-days, every-2-weeks, and every-3-months triggers',
        () {
      // Every 4 days starting Dec 1 09:00; checked on Dec 9 10:00 -> next is Dec 13 09:00
      final todo4Days = TodoItem(
        id: 't3',
        alarmId: 2003,
        title: 'Siram Tanaman',
        hasReminder: true,
        isAlarmMode: true,
        scheduledAt: DateTime(2026, 12, 1, 9, 0),
        recurrence: TodoRecurrence.custom,
        repeatInterval: 4,
        repeatUnit: TodoRepeatUnit.days,
        createdAt: DateTime(2026, 12, 1),
      );
      expect(todo4Days.recurrenceLabel, 'Per 4 hari');
      expect(
        AlarmService.computeNextTrigger(todo4Days, now: DateTime(2026, 12, 9, 10, 0)),
        DateTime(2026, 12, 13, 9, 0),
      );
      // Same boundary day before 09:00 still triggers today at 09:00
      expect(
        AlarmService.computeNextTrigger(todo4Days, now: DateTime(2026, 12, 9, 8, 30)),
        DateTime(2026, 12, 9, 9, 0),
      );

      // Every 2 weeks starting Dec 1 18:00; checked on Dec 10 -> next is Dec 15 18:00
      final todo2Weeks = todo4Days.copyWith(
        scheduledAt: DateTime(2026, 12, 1, 18, 0),
        repeatInterval: 2,
        repeatUnit: TodoRepeatUnit.weeks,
      );
      expect(todo2Weeks.recurrenceLabel, 'Per 2 minggu');
      expect(
        AlarmService.computeNextTrigger(todo2Weeks, now: DateTime(2026, 12, 10, 12, 0)),
        DateTime(2026, 12, 15, 18, 0),
      );

      // Every 3 months starting Jan 31 08:00 -> Apr 30 08:00 (day clamped cleanly)
      final todo3Months = todo4Days.copyWith(
        scheduledAt: DateTime(2026, 1, 31, 8, 0),
        repeatInterval: 3,
        repeatUnit: TodoRepeatUnit.months,
      );
      expect(todo3Months.recurrenceLabel, 'Per 3 bulan');
      expect(
        AlarmService.computeNextTrigger(todo3Months, now: DateTime(2026, 2, 1, 8, 0)),
        DateTime(2026, 4, 30, 8, 0),
      );

      // JSON round-trip preserves custom interval & unit
      final restored = TodoItem.fromJson(todo4Days.toJson());
      expect(restored.recurrence, TodoRecurrence.custom);
      expect(restored.repeatInterval, 4);
      expect(restored.repeatUnit, TodoRepeatUnit.days);
    });
  });

  group('OrdinaStore empty start & finance calculations', () {
    test(
        'starts cleanly empty (Rp 0) and updates balances on income/expense/transfer',
        () async {
      final store = OrdinaStore();
      await store.init();

      expect(store.totalBalance, 0);
      expect(store.wallets.length, 1);
      expect(store.transactions, isEmpty);
      expect(store.todos, isEmpty);
      expect(store.notifications, isEmpty);
      expect(store.shouldShowTour(OrdinaTourIds.beranda), isTrue);
      expect(store.shouldShowTour(OrdinaTourIds.catatKeuangan), isTrue);
      expect(store.shouldShowTour(OrdinaTourIds.tambahTodo), isTrue);

      await store.saveWallet(
        const WalletAccount(
          id: 'bca',
          name: 'Rekening Bank',
          subtitle: 'Tabungan',
          type: WalletType.bank,
          balance: 0,
          accent: WalletAccent.indigo,
        ),
      );

      await store.saveTransaction(
        TransactionItem(
          id: 'tx_inc',
          code: '#INC-01',
          type: TransactionType.income,
          amount: 1000000,
          title: 'Gaji',
          categoryId: 'gaji',
          categoryName: 'Gaji',
          categoryIcon: 'payments',
          walletId: 'bca',
          dateTime: DateTime.now(),
        ),
      );
      expect(store.walletById('bca')!.balance, 1000000);
      expect(store.totalBalance, 1000000);

      await store.saveTransaction(
        TransactionItem(
          id: 'tx_trf',
          code: '#TRF-01',
          type: TransactionType.transfer,
          amount: 250000,
          title: 'Tarik Tunai',
          categoryId: 'transfer',
          categoryName: 'Transfer Dana',
          categoryIcon: 'swap_horiz',
          walletId: 'bca',
          toWalletId: 'dompet',
          dateTime: DateTime.now(),
        ),
      );
      expect(store.walletById('bca')!.balance, 750000);
      expect(store.walletById('dompet')!.balance, 250000);

      await store.saveTransaction(
        TransactionItem(
          id: 'tx_exp',
          code: '#ORD-01',
          type: TransactionType.expense,
          amount: 50000,
          title: 'Makan Siang',
          categoryId: 'makan',
          categoryName: 'Makan',
          categoryIcon: 'restaurant',
          walletId: 'dompet',
          dateTime: DateTime.now(),
        ),
      );
      expect(store.walletById('dompet')!.balance, 200000);
      expect(store.totalBalance, 950000);
    });
  });

  group('OrdinaApp Per-Process Spotlight Tours & Empty Flow', () {
    testWidgets(
        'launches spotlight tour in Beranda, Keuangan, Catat Keuangan, Tugas & Tambah Tugas',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final store = OrdinaStore();
      await tester.runAsync(() => store.init());

      await tester.pumpWidget(OrdinaApp(store: store));
      await tester.pumpAndSettle();

      // 1. Onboarding -> Lewati
      expect(find.text('OrdinaApp'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      // 2. Tur Beranda launches automatically (1 of 6)
      expect(find.text('Tur Beranda • 1 dari 6'), findsOneWidget);
      for (int i = 0; i < 5; i++) {
        await tester.tap(find.text('Lanjut'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Tur Beranda • 6 dari 6'), findsOneWidget);
      await tester.tap(find.text('Selesai'));
      await tester.pumpAndSettle();
      expect(store.shouldShowTour(OrdinaTourIds.beranda), isFalse);

      // Verify clean Rp 0 Beranda
      expect(find.text('Rp 0'), findsWidgets);

      // 3. Switch to Keuangan tab -> Tur Keuangan launches automatically!
      await tester.tap(find.text('Keuangan'));
      await tester.pumpAndSettle();
      expect(find.text('Tur Keuangan • 1 dari 3'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();
      expect(find.text('Belum ada catatan transaksi'), findsOneWidget);

      // 4. Tap Saldo card in Keuangan -> opens Dompet & Rekening!
      expect(find.text('1 dompet'), findsOneWidget);
      await tester.tap(find.text('1 dompet'));
      await tester.pumpAndSettle();
      expect(find.text('Tur Dompet & Rekening • 1 dari 2'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();
      expect(find.text('Dompet & Rekening'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 5. Open Catat Transaksi -> Tur Catat Keuangan + wallet balance in dropdown!
      await tester.tap(find.text('Catat Transaksi'));
      await tester.pumpAndSettle();
      expect(find.text('Tur Catat Keuangan • 1 dari 4'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Dompet Utama (Rp 0)'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Dompet Utama (Rp 0)'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 5. Switch to Tugas tab -> Tur Daftar Tugas launches automatically!
      await tester.tap(find.text('Tugas').last);
      await tester.pumpAndSettle();
      expect(find.text('Tur Daftar Tugas • 1 dari 3'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();

      // 6. Open Tambah Tugas -> Tur Tambah Tugas & Alarm launches automatically!
      await tester.tap(find.text('Tambah Tugas'));
      await tester.pumpAndSettle();
      expect(find.text('Tur Tambah Tugas & Alarm • 1 dari 4'), findsOneWidget);
      await tester.tap(find.text('Lewati'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.arrow_back_rounded));
      await tester.pumpAndSettle();

      // 7. Switch to Pengaturan & scroll to Putar Ulang Tur Aplikasi
      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Putar Ulang Tur Aplikasi'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Putar Ulang Tur Aplikasi'), findsOneWidget);
    });
  });
}
