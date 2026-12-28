import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/transaction_item.dart';
import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/category_catalog.dart';
import '../utils/formatters.dart';
import '../widgets/ordina_components.dart';
import '../widgets/ordina_tour_overlay.dart';
import 'kategori_lainnya_sheet.dart';
import 'wallet_form_screen.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({
    super.key,
    this.initialType = TransactionType.expense,
    this.existing,
  });

  final TransactionType initialType;
  final TransactionItem? existing;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TransactionType _type;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;

  late CategoryItem _selectedCategory;
  late String _walletId;
  late String _toWalletId;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  final _typeSwitcherKey = GlobalKey();
  final _nominalCardKey = GlobalKey();
  final _categoryOrWalletKey = GlobalKey();
  final _detailCardKey = GlobalKey();

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _type = ex?.type ?? widget.initialType;
    _amountCtrl = TextEditingController(
      text: ex != null ? OrdinaFormatters.formatNumber(ex.amount) : '',
    );
    _noteCtrl = TextEditingController(text: ex?.note ?? '');

    final now = ex?.dateTime ?? DateTime.now();
    _selectedDate = now;
    _selectedTime = TimeOfDay.fromDateTime(now);

    _selectedCategory = ex != null
        ? CategoryItem(
            id: ex.categoryId,
            name: ex.categoryName,
            iconKey: ex.categoryIcon,
            isIncome: ex.type == TransactionType.income,
          )
        : (_type == TransactionType.income
            ? CategoryCatalog.defaultIncomeCategories.first
            : CategoryCatalog.defaultExpenseCategories.first);

    final wallets = context.read<OrdinaStore>().wallets;
    _walletId = ex?.walletId ??
        (_type == TransactionType.expense
            ? (wallets.isNotEmpty ? wallets.first.id : 'dompet')
            : (wallets.length > 1 ? wallets[1].id : wallets.first.id));
    _toWalletId = ex?.toWalletId ??
        (wallets.length > 2
            ? wallets[2].id
            : (wallets.length > 1 ? wallets[1].id : wallets.first.id));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _switchType(TransactionType next) {
    setState(() {
      _type = next;
      if (next == TransactionType.expense) {
        _selectedCategory = CategoryCatalog.defaultExpenseCategories.first;
      } else if (next == TransactionType.income) {
        _selectedCategory = CategoryCatalog.defaultIncomeCategories.first;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _save() async {
    final amount = OrdinaFormatters.parseRupiahInput(_amountCtrl.text);
    if (amount <= 0) {
      showOrdinaToast(context, 'Masukkan nominal lebih dari Rp 0', isError: true);
      return;
    }

    if (_type == TransactionType.transfer && _walletId == _toWalletId) {
      showOrdinaToast(
        context,
        'Pilih dompet tujuan yang berbeda untuk transfer',
        isError: true,
      );
      return;
    }

    final store = context.read<OrdinaStore>();
    final dt = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    final note = _noteCtrl.text.trim();
    final toWallet = store.walletById(_toWalletId);
    final title = _type == TransactionType.transfer
        ? (note.isNotEmpty
            ? note
            : 'Transfer ke ${toWallet?.name ?? 'Akun Lain'}')
        : (note.isNotEmpty ? note : _selectedCategory.name);

    final prefix = switch (_type) {
      TransactionType.expense => 'ORD',
      TransactionType.income => 'INC',
      TransactionType.transfer => 'TRF',
    };
    final stamp =
        '${dt.year.toString().substring(2)}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}';

    final tx = TransactionItem(
      id: widget.existing?.id ?? 'tx_${DateTime.now().millisecondsSinceEpoch}',
      code: widget.existing?.code ??
          '#$prefix-$stamp-${(store.transactions.length + 1).toString().padLeft(2, '0')}',
      type: _type,
      amount: amount,
      title: title,
      categoryId: _type == TransactionType.transfer
          ? 'transfer'
          : _selectedCategory.id,
      categoryName: _type == TransactionType.transfer
          ? 'Transfer Dana'
          : _selectedCategory.name,
      categoryIcon: _type == TransactionType.transfer
          ? 'swap_horiz'
          : _selectedCategory.iconKey,
      walletId: _walletId,
      toWalletId: _type == TransactionType.transfer ? _toWalletId : null,
      dateTime: dt,
      note: note,
    );

    await store.saveTransaction(tx, isEdit: _isEdit);
    if (!mounted) return;
    final msg = switch (_type) {
      TransactionType.expense => 'Transaksi berhasil disimpan',
      TransactionType.income => 'Pemasukan berhasil dicatat',
      TransactionType.transfer => 'Transfer dana berhasil dicatat',
    };
    showOrdinaToast(context, msg);
    Navigator.of(context).pop(tx);
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<OrdinaStore>();
    final cs = Theme.of(context).colorScheme;
    final wallets = store.wallets;

    final headerTitle = switch (_type) {
      TransactionType.expense => _isEdit ? 'Ubah Pengeluaran' : 'Catat Keuangan',
      TransactionType.income => _isEdit ? 'Ubah Pemasukan' : 'Catat Pemasukan',
      TransactionType.transfer => _isEdit ? 'Ubah Transfer' : 'Transfer Dana',
    };

    final nominalColor = switch (_type) {
      TransactionType.expense => cs.onSurface,
      TransactionType.income => OrdinaColors.secondary,
      TransactionType.transfer => OrdinaColors.primary,
    };

    final quickAmounts = switch (_type) {
      TransactionType.expense => [
          ('25 rb', '25.000'),
          ('50 rb', '50.000'),
          ('100 rb', '100.000'),
          ('250 rb', '250.000'),
        ],
      TransactionType.income => [
          ('100 rb', '100.000'),
          ('250 rb', '250.000'),
          ('500 rb', '500.000'),
          ('1 jt', '1.000.000'),
        ],
      TransactionType.transfer => [
          ('50 rb', '50.000'),
          ('100 rb', '100.000'),
          ('250 rb', '250.000'),
          ('500 rb', '500.000'),
        ],
    };

    final categories = _type == TransactionType.income
        ? store.incomeCategories()
        : store.expenseCategories();

    final formattedTime =
        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

    final showTour = !_isEdit &&
        store.shouldShowTour(OrdinaTourIds.catatKeuangan);

    return ProcessTourWrapper(
      showTour: showTour,
      tourTitle: 'Tur Catat Keuangan',
      onFinish: () => store.markTourSeen(OrdinaTourIds.catatKeuangan),
      steps: [
        TourStepItem(
          targetKey: _typeSwitcherKey,
          title: 'Pilih Jenis Transaksi',
          description:
              'Beralih dengan cepat antara Pengeluaran, Pemasukan, atau Transfer antar dompet/rekening.',
          icon: Icons.swap_horiz_rounded,
          highlightRadius: 999,
        ),
        TourStepItem(
          targetKey: _nominalCardKey,
          title: 'Nominal & Preset Cepat',
          description:
              'Ketik nominal Rupiah secara langsung atau tap tombol cepat (25 rb, 50 rb, 100 rb) biar makin praktis.',
          icon: Icons.payments_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
        TourStepItem(
          targetKey: _categoryOrWalletKey,
          title: 'Kategori & Kustom',
          description:
              'Pilih kategori transaksi atau ketuk "Lainnya" untuk membuat kategori kustom sendiri lengkap dengan ikonnya.',
          icon: Icons.category_outlined,
          highlightRadius: OrdinaRadii.md,
        ),
        TourStepItem(
          targetKey: _detailCardKey,
          title: 'Sumber Dana & Catatan',
          description:
              'Tentukan tanggal, waktu, dompet yang digunakan, serta catatan opsional. Saldo dompet otomatis diperbarui saat disimpan.',
          icon: Icons.account_balance_wallet_outlined,
          highlightRadius: OrdinaRadii.lg,
        ),
      ],
      child: Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            OrdinaTaskHeader(title: headerTitle),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    OrdinaSpacing.pageMargin,
                    4,
                    OrdinaSpacing.pageMargin,
                    24,
                  ),
                  children: [
                    // Segmented Type Switcher
                    Container(
                      key: _typeSwitcherKey,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _TypeTab(
                              label: 'Pengeluaran',
                              icon: Icons.arrow_upward_rounded,
                              activeColor: OrdinaColors.error,
                              selected: _type == TransactionType.expense,
                              onTap: () => _switchType(TransactionType.expense),
                            ),
                          ),
                          Expanded(
                            child: _TypeTab(
                              label: 'Pemasukan',
                              icon: Icons.arrow_downward_rounded,
                              activeColor: OrdinaColors.secondary,
                              selected: _type == TransactionType.income,
                              onTap: () => _switchType(TransactionType.income),
                            ),
                          ),
                          Expanded(
                            child: _TypeTab(
                              label: 'Transfer',
                              icon: Icons.swap_horiz_rounded,
                              activeColor: OrdinaColors.primary,
                              selected: _type == TransactionType.transfer,
                              onTap: () => _switchType(TransactionType.transfer),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Nominal Card
                    OrdinaCard(
                      key: _nominalCardKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            switch (_type) {
                              TransactionType.expense => 'Nominal Transaksi',
                              TransactionType.income => 'Nominal Pemasukan',
                              TransactionType.transfer => 'Nominal Transfer',
                            },
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                'Rp',
                                style: OrdinaTypography.headlineMd(
                                  color: _type == TransactionType.expense
                                      ? cs.onSurfaceVariant
                                      : nominalColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _amountCtrl,
                                  keyboardType: TextInputType.number,
                                  style: OrdinaTypography.displayLgMobile(
                                    color: nominalColor,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '0',
                                    filled: false,
                                    border: InputBorder.none,
                                    enabledBorder: InputBorder.none,
                                    focusedBorder: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(
                            color: cs.outlineVariant.withValues(alpha: 0.45),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: quickAmounts.map((q) {
                              return InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => setState(() => _amountCtrl.text = q.$2),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    q.$1,
                                    style: OrdinaTypography.monoSm(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Category Grid (Expense / Income) OR Transfer Wallet Route
                    if (_type != TransactionType.transfer) ...[
                      Text(
                        _type == TransactionType.income
                            ? 'Sumber Pemasukan'
                            : 'Pilih Kategori',
                        style: OrdinaTypography.titleMd(color: cs.onSurface),
                      ),
                      const SizedBox(height: 10),
                      GridView.builder(
                        key: _categoryOrWalletKey,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: categories.length + 1,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1.25,
                        ),
                        itemBuilder: (context, idx) {
                          if (idx == categories.length) {
                            return InkWell(
                              borderRadius:
                                  BorderRadius.circular(OrdinaRadii.md),
                              onTap: () async {
                                final picked = await showKategoriLainnyaSheet(
                                  context,
                                  isIncome: _type == TransactionType.income,
                                );
                                if (picked != null) {
                                  setState(() => _selectedCategory = picked);
                                }
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: cs.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(OrdinaRadii.md),
                                  border: Border.all(
                                    color: cs.outlineVariant
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.more_horiz_rounded,
                                      size: 22,
                                      color: cs.onSurfaceVariant,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Lainnya',
                                      style: OrdinaTypography.labelMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final cat = categories[idx];
                          final selected = _selectedCategory.id == cat.id;
                          final activeBg = _type == TransactionType.income
                              ? OrdinaColors.secondaryTint
                              : OrdinaColors.primaryTint;
                          final activeFg = _type == TransactionType.income
                              ? OrdinaColors.secondary
                              : OrdinaColors.primary;

                          return InkWell(
                            borderRadius: BorderRadius.circular(OrdinaRadii.md),
                            onTap: () =>
                                setState(() => _selectedCategory = cat),
                            child: Container(
                              decoration: BoxDecoration(
                                color: selected
                                    ? activeBg
                                    : cs.surfaceContainerLowest,
                                borderRadius:
                                    BorderRadius.circular(OrdinaRadii.md),
                                border: Border.all(
                                  color: selected
                                      ? activeFg.withValues(alpha: 0.35)
                                      : cs.outlineVariant
                                          .withValues(alpha: 0.35),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    CategoryCatalog.iconForKey(cat.iconKey),
                                    size: 22,
                                    color: selected
                                        ? activeFg
                                        : cs.onSurfaceVariant,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    cat.name,
                                    style: OrdinaTypography.labelMd(
                                      color: selected
                                          ? activeFg
                                          : cs.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ] else ...[
                      Text(
                        'Pindah Antar Sumber Dana',
                        style: OrdinaTypography.titleMd(color: cs.onSurface),
                      ),
                      const SizedBox(height: 10),
                      if (wallets.length < 2)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: OrdinaCard(
                            color: OrdinaColors.tertiaryTint,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const WalletFormScreen(),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: OrdinaColors.tertiary,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Baru ada 1 dompet. Ketuk di sini untuk tambah Rekening Bank / E-Wallet agar bisa transfer dana.',
                                    style: OrdinaTypography.labelMd(
                                      color: OrdinaColors.tertiary,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.add_circle_outline_rounded,
                                  color: OrdinaColors.tertiary,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      OrdinaCard(
                        key: _categoryOrWalletKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Dari Sumber Dana',
                              style: OrdinaTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: wallets.any((w) => w.id == _walletId)
                                  ? _walletId
                                  : wallets.first.id,
                              items: wallets
                                  .map(
                                    (w) => DropdownMenuItem(
                                      value: w.id,
                                      child: Text(
                                        '${w.name} (${OrdinaFormatters.formatRupiah(w.balance)})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _walletId = v);
                              },
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Divider(
                                    color: cs.outlineVariant
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: () => setState(() {
                                      final tmp = _walletId;
                                      _walletId = _toWalletId;
                                      _toWalletId = tmp;
                                    }),
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: const BoxDecoration(
                                        color: OrdinaColors.primaryTint,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.swap_vert_rounded,
                                        size: 20,
                                        color: OrdinaColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(
                                    color: cs.outlineVariant
                                        .withValues(alpha: 0.35),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Ke Sumber Dana',
                              style: OrdinaTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: wallets.any((w) => w.id == _toWalletId)
                                  ? _toWalletId
                                  : wallets.last.id,
                              items: wallets
                                  .map(
                                    (w) => DropdownMenuItem(
                                      value: w.id,
                                      child: Text(
                                        '${w.name} (${OrdinaFormatters.formatRupiah(w.balance)})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _toWalletId = v);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Detail Tambahan
                    Text(
                      'Detail Tambahan',
                      style: OrdinaTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 10),
                    OrdinaCard(
                      key: _detailCardKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Tanggal',
                                      style: OrdinaTypography.labelMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(
                                        OrdinaRadii.sm,
                                      ),
                                      onTap: _pickDate,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 11,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.surface,
                                          borderRadius: BorderRadius.circular(
                                            OrdinaRadii.sm,
                                          ),
                                          border: Border.all(
                                            color: cs.outlineVariant
                                                .withValues(alpha: 0.55),
                                          ),
                                        ),
                                        child: Text(
                                          OrdinaFormatters.formatDateShort(
                                            _selectedDate,
                                          ),
                                          style: OrdinaTypography.bodyMd(
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Waktu',
                                      style: OrdinaTypography.labelMd(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(
                                        OrdinaRadii.sm,
                                      ),
                                      onTap: _pickTime,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 11,
                                        ),
                                        decoration: BoxDecoration(
                                          color: cs.surface,
                                          borderRadius: BorderRadius.circular(
                                            OrdinaRadii.sm,
                                          ),
                                          border: Border.all(
                                            color: cs.outlineVariant
                                                .withValues(alpha: 0.55),
                                          ),
                                        ),
                                        child: Text(
                                          formattedTime,
                                          style: OrdinaTypography.monoSm(
                                            color: cs.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (_type != TransactionType.transfer) ...[
                            const SizedBox(height: 14),
                            Text(
                              _type == TransactionType.income
                                  ? 'Masuk ke Sumber Dana'
                                  : 'Sumber Dana',
                              style: OrdinaTypography.labelMd(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              isExpanded: true,
                              initialValue: wallets.any((w) => w.id == _walletId)
                                  ? _walletId
                                  : wallets.first.id,
                              items: wallets
                                  .map(
                                    (w) => DropdownMenuItem(
                                      value: w.id,
                                      child: Text(
                                        '${w.name} (${OrdinaFormatters.formatRupiah(w.balance)})',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _walletId = v);
                              },
                            ),
                          ],
                          const SizedBox(height: 14),
                          Text(
                            'Catatan (opsional)',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _noteCtrl,
                            decoration: InputDecoration(
                              hintText: switch (_type) {
                                TransactionType.expense =>
                                  'Contoh: Makan malam bersama tim',
                                TransactionType.income =>
                                  'Contoh: Pembayaran proyek desain',
                                TransactionType.transfer =>
                                  'Contoh: Top up saldo e-wallet bulanan',
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Fixed Submit Bar
            Container(
              padding: const EdgeInsets.fromLTRB(
                OrdinaSpacing.pageMargin,
                14,
                OrdinaSpacing.pageMargin,
                16,
              ),
              decoration: BoxDecoration(
                color: cs.surfaceContainerLowest,
                border: Border(
                  top: BorderSide(
                    color: cs.outlineVariant.withValues(alpha: 0.35),
                  ),
                ),
                boxShadow: OrdinaTheme.bottomBarShadow,
              ),
              child: OrdinaPrimaryButton(
                label: switch (_type) {
                  TransactionType.expense => 'Simpan Transaksi',
                  TransactionType.income => 'Simpan Pemasukan',
                  TransactionType.transfer => 'Simpan Transfer',
                },
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  const _TypeTab({
    required this.label,
    required this.icon,
    required this.activeColor,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color activeColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? cs.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x0F0B1C30),
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? activeColor : cs.onSurfaceVariant,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: OrdinaTypography.labelMd(
                  color: selected ? activeColor : cs.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
