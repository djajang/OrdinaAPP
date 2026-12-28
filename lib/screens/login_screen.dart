import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../state/ordina_store.dart';
import '../theme/ordina_theme.dart';
import '../widgets/ordina_components.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscurePassword = true;
  bool _isRegisterMode = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final store = context.read<OrdinaStore>();
    final res = _isRegisterMode
        ? await store.registerWithEmail(
            _nameCtrl.text,
            _emailCtrl.text,
            _passwordCtrl.text,
          )
        : await store.signInWithEmail(_emailCtrl.text, _passwordCtrl.text);

    if (!mounted) return;
    setState(() => _isLoading = false);

    showOrdinaToast(context, res.message, isError: !res.success);
    if (res.success && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    final res = await context.read<OrdinaStore>().signInWithGoogle();
    if (!mounted) return;
    setState(() => _isLoading = false);

    showOrdinaToast(context, res.message, isError: !res.success);
    if (res.success && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _forgotPassword() async {
    final msg = await context.read<OrdinaStore>().sendPasswordReset(
          _emailCtrl.text.trim(),
        );
    if (!mounted) return;
    showOrdinaToast(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final store = context.watch<OrdinaStore>();

    return Scaffold(
      backgroundColor: cs.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: OrdinaSpacing.pageMargin,
            vertical: OrdinaSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Back & Brand
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (Navigator.of(context).canPop())
                    OrdinaCircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => Navigator.of(context).pop(),
                    )
                  else
                    const SizedBox(width: 40, height: 40),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(OrdinaRadii.sm),
                        child: Image.asset(
                          'assets/images/ordina_logo.png',
                          width: 32,
                          height: 32,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'OrdinaApp',
                        style: OrdinaTypography.titleMd(
                          color: OrdinaColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 40, height: 40),
                ],
              ),
              const SizedBox(height: 32),

              Text(
                _isRegisterMode ? 'Buat akun baru' : 'Selamat datang kembali',
                style: OrdinaTypography.displayLgMobile(color: cs.onSurface),
              ),
              const SizedBox(height: 6),
              Text(
                _isRegisterMode
                    ? 'Daftar untuk menyimpan catatan keuangan & jadwal alarm di cloud.'
                    : 'Masuk untuk menyinkronkan catatan keuangan dan jadwal tugasmu.',
                style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
              ),
              const SizedBox(height: 24),

              // Main Auth Card
              OrdinaCard(
                padding: const EdgeInsets.all(OrdinaSpacing.xl),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isRegisterMode) ...[
                        Text(
                          'Nama Lengkap',
                          style: OrdinaTypography.labelMd(
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Masukkan nama lengkap',
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
                        ),
                        const SizedBox(height: 16),
                      ],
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
                        decoration: const InputDecoration(
                          hintText: 'contoh@email.com',
                        ),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Masukkan email yang valid'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kata Sandi',
                            style: OrdinaTypography.labelMd(
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          if (!_isRegisterMode)
                            GestureDetector(
                              onTap: _forgotPassword,
                              child: Text(
                                'Lupa kata sandi?',
                                style: OrdinaTypography.labelMd(
                                  color: OrdinaColors.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _obscurePassword,
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Minimal 6 karakter'
                            : null,
                        decoration: InputDecoration(
                          hintText: 'Minimal 6 karakter',
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              size: 18,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      OrdinaPrimaryButton(
                        label: _isRegisterMode ? 'Daftar Akun' : 'Masuk ke Akun',
                        isLoading: _isLoading,
                        onPressed: _submitEmail,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: Divider(color: cs.outlineVariant.withValues(alpha: 0.4))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              'atau',
                              style: OrdinaTypography.labelSm(
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: cs.outlineVariant.withValues(alpha: 0.4))),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _isLoading ? null : _signInWithGoogle,
                          style: TextButton.styleFrom(
                            backgroundColor: cs.surfaceContainerLow,
                            foregroundColor: cs.onSurface,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: const StadiumBorder(),
                          ),
                          icon: const Icon(
                            Icons.g_mobiledata_rounded,
                            size: 24,
                            color: OrdinaColors.primary,
                          ),
                          label: Text(
                            'Masuk dengan Google',
                            style: OrdinaTypography.labelLg(color: cs.onSurface),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          store.isFirebaseReady
                              ? 'Firebase Cloud Sync aktif'
                              : 'Mode Hybrid Lokal aktif (siap hubung Firebase)',
                          style: OrdinaTypography.labelSm(
                            color: store.isFirebaseReady
                                ? OrdinaColors.secondary
                                : cs.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isRegisterMode ? 'Sudah punya akun? ' : 'Belum punya akun? ',
                      style: OrdinaTypography.bodyMd(color: cs.onSurfaceVariant),
                    ),
                    GestureDetector(
                      onTap: () =>
                          setState(() => _isRegisterMode = !_isRegisterMode),
                      child: Text(
                        _isRegisterMode ? 'Masuk sekarang' : 'Daftar sekarang',
                        style: OrdinaTypography.labelLg(
                          color: OrdinaColors.primary,
                        ),
                      ),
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
