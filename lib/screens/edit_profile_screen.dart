import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../widgets/ordina_components.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _nicknameCtrl;
  late final TextEditingController _emailCtrl;
  late String _initials;

  @override
  void initState() {
    super.initState();
    final p = context.read<OrdinaStore>().profile;
    _fullNameCtrl = TextEditingController(text: p.fullName);
    _nicknameCtrl = TextEditingController(text: p.nickname);
    _emailCtrl = TextEditingController(text: p.email);
    _initials = p.initials;
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _nicknameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _editInitials() async {
    final ctrl = TextEditingController(text: _initials);
    final res = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti Inisial Avatar'),
        content: TextField(
          controller: ctrl,
          maxLength: 2,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(hintText: 'Contoh: RN'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text.trim().toUpperCase()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (res != null && res.isNotEmpty) {
      setState(() => _initials = res);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await context.read<OrdinaStore>().updateProfile(
          fullName: _fullNameCtrl.text,
          nickname: _nicknameCtrl.text,
          email: _emailCtrl.text,
          initials: _initials,
        );
    if (!mounted) return;
    showOrdinaToast(context, 'Profil berhasil diperbarui');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: Column(
          children: [
            const OrdinaTaskHeader(title: 'Ubah Profil'),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    OrdinaSpacing.pageMargin,
                    8,
                    OrdinaSpacing.pageMargin,
                    24,
                  ),
                  children: [
                    // Avatar Preview
                    Column(
                      children: [
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: OrdinaColors.primaryTint,
                            shape: BoxShape.circle,
                            boxShadow: OrdinaTheme.cardShadow,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _initials,
                            style: OrdinaTypography.displayLgMobile(
                              color: OrdinaColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OrdinaSecondaryChipButton(
                          label: 'Ganti Inisial',
                          icon: Icons.photo_camera_outlined,
                          onTap: _editInitials,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    OrdinaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nama Lengkap',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _fullNameCtrl,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Nama Panggilan (untuk sapaan)',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _nicknameCtrl,
                            validator: (v) =>
                                (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Email',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) => (v == null || !v.contains('@'))
                                ? 'Format email tidak valid'
                                : null,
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
                label: 'Simpan Profil',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
