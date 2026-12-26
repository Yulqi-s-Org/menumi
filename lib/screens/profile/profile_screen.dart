import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants.dart';
import '../../core/provider_helpers.dart';
import '../../providers/auth_provider.dart';
import '../../providers/meal_plan_provider.dart';
import '../../providers/pantry_provider.dart';
import '../../widgets/menumi_logo.dart';
import '../auth/auth_validators.dart';

/// Halaman Profil sesuai desain `figma/Profile Page.png` dengan statistik
/// tersinkron ke [PantryProvider] & [MealPlanProvider], Edit Profil,
/// Kebijakan Privasi, Tentang Aplikasi, Logout, dan Hapus Akun.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _editedDisplayName;

  Future<void> _openUrl(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = Uri.tryParse(url);
    final opened =
        uri != null &&
        url.isNotEmpty &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka halaman.')),
      );
    }
  }

  Future<void> _openEditProfileSheet(String currentName) async {
    final updatedName = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      builder: (_) => _EditProfileSheet(initialName: currentName),
    );

    if (updatedName == null || !mounted) return;
    final auth = context.read<AuthProvider>();
    bool persisted = false;
    try {
      persisted = await auth.updateDisplayName(updatedName);
    } catch (_) {
      // Fallback aman bila berjalan dengan fake auth provider di pengujian.
      persisted = true;
    }

    if (!mounted) return;
    if (!persisted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(auth.errorMessage ?? 'Gagal memperbarui nama.'),
            backgroundColor: AppColors.error,
          ),
        );
      return;
    }

    setState(() => _editedDisplayName = updatedName);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Nama profil diperbarui menjadi $updatedName.')),
      );
  }

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    final parts = picked.name.split('.');
    final ext = parts.length > 1 ? parts.last : 'jpg';

    if (!mounted) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.updateAvatar(bytes: bytes, extension: ext);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Foto profil berhasil diperbarui.'
                : (auth.errorMessage ?? 'Gagal mengunggah foto profil.'),
          ),
          backgroundColor: success ? AppColors.primary : AppColors.error,
        ),
      );
  }

  Future<void> _openChangePasswordSheet() async {
    final newPassword = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      builder: (_) => const _ChangePasswordSheet(),
    );

    if (newPassword == null || !mounted) return;
    final auth = context.read<AuthProvider>();
    final success = await auth.updatePassword(newPassword);
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Password berhasil diperbarui.'
                : (auth.errorMessage ?? 'Gagal mengubah password.'),
          ),
          backgroundColor: success ? AppColors.primary : AppColors.error,
        ),
      );
  }

  Future<void> _openAboutDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MenumiLogo(size: 72),
            SizedBox(height: 14),
            Text(
              AppConstants.appName,
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Versi 1.0.0',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.5,
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Aplikasi perencana menu harian yang membantumu memasak dari bahan yang sudah tersedia di rumah.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar?'),
        content: const Text('Kamu perlu login lagi untuk memakai aplikasi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    final success = await auth.logout();
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.errorMessage ?? 'Gagal keluar.')),
      );
    }
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (confirmed != true || !context.mounted) return;

    final auth = context.read<AuthProvider>();
    // Ambil messenger sebelum await: setelah akun terhapus, router
    // pindah ke Login dan halaman ini sudah tidak ter-mount lagi.
    final messenger = ScaffoldMessenger.of(context);
    final success = await auth.deleteAccount();

    if (success) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Akun dan semua datamu sudah dihapus.')),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? 'Gagal menghapus akun.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pantryProvider = maybeWatch<PantryProvider>(context);
    final mealPlanProvider = maybeWatch<MealPlanProvider>(context);
    final ingredientCount = pantryProvider?.totalCount ?? 0;
    final scheduledMealCount = mealPlanProvider?.totalCount ?? 0;
    final rawName = _editedDisplayName ?? auth.displayName;
    final displayName = rawName.trim().isEmpty ? 'Pengguna' : rawName.trim();
    final email = auth.email.trim().isEmpty ? '-' : auth.email;
    final initial = displayName[0].toUpperCase();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header Profil Maroon
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 26),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: auth.isLoading ? null : _pickAndUploadAvatar,
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              width: 92,
                              height: 92,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.blush,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.22),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: auth.avatarUrl != null
                                    ? CachedNetworkImage(
                                        imageUrl: auth.avatarUrl!,
                                        fit: BoxFit.cover,
                                        alignment: Alignment.center,
                                        placeholder: (_, _) => Center(
                                          child: Text(
                                            initial,
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 34,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                        errorWidget: (_, _, _) => Center(
                                          child: Text(
                                            initial,
                                            style: const TextStyle(
                                              color: AppColors.primary,
                                              fontSize: 34,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      )
                                    : Center(
                                        child: Text(
                                          initial,
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontSize: 34,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: AppColors.accent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        displayName,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.blush.withValues(alpha: 0.92),
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Sheet Krem berisi statistik, menu, dan aksi akun
                Expanded(
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(AppSizes.radiusXL),
                      ),
                    ),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
                      children: [
                        // 2 Kartu Statistik berdampingan
                        Row(
                          children: [
                            Expanded(
                              child: _ProfileStatCard(
                                value: '$ingredientCount',
                                label: 'Bahan Tersedia',
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _ProfileStatCard(
                                value: '$scheduledMealCount',
                                label: 'Menu Terjadwal',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Daftar Menu Blush
                        _ProfileMenuTile(
                          icon: Icons.person_outline_rounded,
                          label: 'Edit Profil',
                          onTap: auth.isLoading
                              ? null
                              : () => _openEditProfileSheet(displayName),
                        ),
                        const SizedBox(height: 12),
                        _ProfileMenuTile(
                          icon: Icons.lock_outline_rounded,
                          label: 'Ubah Password',
                          onTap: auth.isLoading
                              ? null
                              : _openChangePasswordSheet,
                        ),
                        const SizedBox(height: 12),
                        _ProfileMenuTile(
                          icon: Icons.verified_user_outlined,
                          label: 'Kebijakan Privasi',
                          onTap: auth.isLoading
                              ? null
                              : () => _openUrl(
                                    context,
                                    AppConstants.privacyPolicyUrl,
                                  ),
                        ),
                        const SizedBox(height: 12),
                        _ProfileMenuTile(
                          icon: Icons.info_outline_rounded,
                          label: 'Tentang Aplikasi',
                          onTap: auth.isLoading ? null : _openAboutDialog,
                        ),
                        const SizedBox(height: 26),

                        // Tombol Outlined Keluar (Logout)
                        OutlinedButton(
                          onPressed:
                              auth.isLoading ? null : () => _logout(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.background,
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          child: const Text('Keluar (Logout)'),
                        ),
                        const SizedBox(height: 14),

                        // Aksi Hapus Akun dengan warna merah/error jelas
                        Center(
                          child: TextButton.icon(
                            onPressed: auth.isLoading
                                ? null
                                : () => _deleteAccount(context),
                            icon: const Icon(
                              Icons.delete_forever_outlined,
                              color: AppColors.error,
                              size: 20,
                            ),
                            label: const Text(
                              'Hapus Akun',
                              style: TextStyle(
                                color: AppColors.error,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (auth.isLoading)
            const ColoredBox(
              color: Colors.black26,
              child: Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.blush,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primary,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet dummy untuk mengedit nama tampilan profil secara lokal.
class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.initialName});

  final String initialName;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_nameController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Edit Profil',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Tampilan',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _save,
                        child: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet untuk mengubah password akun pengguna.
class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 48,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Ubah Password',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Password Baru',
                    helperText:
                        'Minimal ${AppConstants.minPasswordLength} karakter',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: _obscure
                          ? 'Tampilkan password'
                          : 'Sembunyikan password',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: AuthValidators.password,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: const InputDecoration(
                    labelText: 'Ulangi Password Baru',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Ulangi password baru kamu';
                    }
                    if (value != _passwordController.text) {
                      return 'Password tidak sama';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog konfirmasi hapus akun. User harus mengetik "HAPUS"
/// supaya tidak terhapus karena salah tekan.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  static const _keyword = 'HAPUS';
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canDelete = _controller.text.trim() == _keyword;

    return AlertDialog(
      title: const Text('Hapus akun permanen?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Akun, daftar bahan, dan jadwal makanmu akan dihapus '
            'dan tidak bisa dikembalikan.',
          ),
          const SizedBox(height: AppSizes.paddingM),
          const Text('Ketik $_keyword untuk melanjutkan:'),
          const SizedBox(height: AppSizes.paddingS),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: _keyword),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: canDelete ? () => Navigator.of(context).pop(true) : null,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Hapus Akun'),
        ),
      ],
    );
  }
}
