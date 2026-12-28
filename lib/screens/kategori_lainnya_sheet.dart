import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../utils/category_catalog.dart';
import '../widgets/ordina_components.dart';

Future<CategoryItem?> showKategoriLainnyaSheet(
  BuildContext context, {
  required bool isIncome,
}) {
  final cs = Theme.of(context).colorScheme;
  return showModalBottomSheet<CategoryItem>(
    context: context,
    isScrollControlled: true,
    backgroundColor: cs.surfaceContainerLowest,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(OrdinaRadii.xl)),
    ),
    builder: (ctx) => _KategoriLainnyaSheetBody(isIncome: isIncome),
  );
}

class _KategoriLainnyaSheetBody extends StatefulWidget {
  const _KategoriLainnyaSheetBody({required this.isIncome});

  final bool isIncome;

  @override
  State<_KategoriLainnyaSheetBody> createState() =>
      _KategoriLainnyaSheetBodyState();
}

class _KategoriLainnyaSheetBodyState extends State<_KategoriLainnyaSheetBody> {
  final _customNameCtrl = TextEditingController();
  String _selectedExtraId = CategoryCatalog.extraExpenseCategories.first.id;
  String _selectedIconKey = CategoryCatalog.customIconKeys.first;

  @override
  void dispose() {
    _customNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final customName = _customNameCtrl.text.trim();
    if (customName.isNotEmpty) {
      final created = await context.read<OrdinaStore>().addCustomCategory(
            name: customName,
            iconKey: _selectedIconKey,
            isIncome: widget.isIncome,
          );
      if (!mounted) return;
      Navigator.of(context).pop(created);
      return;
    }

    final selected = CategoryCatalog.extraExpenseCategories.firstWhere(
      (c) => c.id == _selectedExtraId,
      orElse: () => CategoryCatalog.extraExpenseCategories.first,
    );
    Navigator.of(context).pop(
      CategoryItem(
        id: selected.id,
        name: selected.name,
        iconKey: selected.iconKey,
        isIncome: widget.isIncome,
        isExtra: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          OrdinaSpacing.xl,
          OrdinaSpacing.xl,
          OrdinaSpacing.xl,
          OrdinaSpacing.xl + bottomInset,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Kategori Lainnya',
                          style: OrdinaTypography.headlineMd(color: cs.onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pilih kategori tambahan atau buat sendiri',
                          style: OrdinaTypography.bodyMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OrdinaCircleIconButton(
                    icon: Icons.close_rounded,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 6 Extra Categories Grid
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: CategoryCatalog.extraExpenseCategories.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1.25,
                ),
                itemBuilder: (context, i) {
                  final cat = CategoryCatalog.extraExpenseCategories[i];
                  final selected =
                      _customNameCtrl.text.trim().isEmpty &&
                      _selectedExtraId == cat.id;
                  return InkWell(
                    borderRadius: BorderRadius.circular(OrdinaRadii.md),
                    onTap: () => setState(() {
                      _selectedExtraId = cat.id;
                      _customNameCtrl.clear();
                    }),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? OrdinaColors.primaryTint
                            : cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(OrdinaRadii.md),
                        border: Border.all(
                          color: selected
                              ? OrdinaColors.primary.withValues(alpha: 0.35)
                              : cs.outlineVariant.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            CategoryCatalog.iconForKey(cat.iconKey),
                            size: 22,
                            color: selected
                                ? OrdinaColors.primary
                                : cs.onSurfaceVariant,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cat.name,
                            style: OrdinaTypography.labelMd(
                              color: selected
                                  ? OrdinaColors.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Custom Category Form
              Container(
                padding: const EdgeInsets.all(OrdinaSpacing.lg),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(OrdinaRadii.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambah Kategori Baru',
                      style: OrdinaTypography.titleMd(color: cs.onSurface),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _customNameCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Contoh: Hobi & Koleksi',
                        fillColor: cs.surfaceContainerLowest,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Pilih Ikon',
                      style: OrdinaTypography.labelMd(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: CategoryCatalog.customIconKeys.map((key) {
                        final selected = _selectedIconKey == key;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(OrdinaRadii.sm),
                              onTap: () =>
                                  setState(() => _selectedIconKey = key),
                              child: Container(
                                height: 40,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? OrdinaColors.primary
                                      : cs.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(OrdinaRadii.sm),
                                  border: selected
                                      ? null
                                      : Border.all(
                                          color: cs.outlineVariant
                                              .withValues(alpha: 0.45),
                                        ),
                                ),
                                child: Icon(
                                  CategoryCatalog.iconForKey(key),
                                  size: 20,
                                  color: selected
                                      ? OrdinaColors.onPrimary
                                      : cs.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    OrdinaPrimaryButton(
                      label: 'Simpan & Pilih Kategori',
                      icon: Icons.check_rounded,
                      onPressed: _confirm,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
