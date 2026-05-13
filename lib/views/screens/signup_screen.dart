import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/constants.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hidePass = true;
  bool _hideConfirm = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = await auth.signUp(_nameCtrl.text, _emailCtrl.text, _passCtrl.text);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppStrings.signUpSuccess), backgroundColor: AppColors.primary),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary),
          onPressed: () { auth.clearError(); Navigator.pop(context); },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(AppStrings.signUp, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              Text(AppStrings.signUpSubtitle, style: TextStyle(fontSize: 14, color: AppColors.textSecondary)),
              const SizedBox(height: 32),
              Form(
                key: _formKey,
                child: Column(children: [
                  TextFormField(
                    controller: _nameCtrl, textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(labelText: AppStrings.fullName, prefixIcon: Icon(Icons.person_outline, color: AppColors.textSecondary)),
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'Masukkan nama lengkap' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(labelText: AppStrings.email, prefixIcon: Icon(Icons.email_outlined, color: AppColors.textSecondary)),
                    validator: (v) { if (v == null || v.trim().isEmpty) return 'Masukkan email'; if (!v.contains('@')) return 'Email tidak valid'; return null; },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passCtrl, obscureText: _hidePass,
                    decoration: InputDecoration(labelText: AppStrings.password, prefixIcon: Icon(Icons.lock_outline, color: AppColors.textSecondary),
                      suffixIcon: IconButton(icon: Icon(_hidePass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary), onPressed: () => setState(() => _hidePass = !_hidePass))),
                    validator: (v) { if (v == null || v.isEmpty) return 'Masukkan password'; if (v.length < 6) return 'Minimal 6 karakter'; return null; },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmCtrl, obscureText: _hideConfirm,
                    decoration: InputDecoration(labelText: AppStrings.confirmPassword, prefixIcon: Icon(Icons.lock_outline, color: AppColors.textSecondary),
                      suffixIcon: IconButton(icon: Icon(_hideConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: AppColors.textSecondary), onPressed: () => setState(() => _hideConfirm = !_hideConfirm))),
                    validator: (v) => v != _passCtrl.text ? 'Password tidak cocok' : null,
                  ),
                  if (auth.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.error.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                      child: Row(children: [Icon(Icons.error_outline, color: AppColors.error, size: 18), const SizedBox(width: 10), Expanded(child: Text(auth.errorMessage!, style: TextStyle(color: AppColors.error, fontSize: 13)))]),
                    ),
                  ],
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity, height: 52,
                    child: ElevatedButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: auth.isLoading ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(Colors.white))) : Text(AppStrings.signUp),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(AppStrings.hasAccount, style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                GestureDetector(onTap: () { auth.clearError(); Navigator.pop(context); }, child: Text(AppStrings.login, style: TextStyle(color: AppColors.primary, fontSize: 14, fontWeight: FontWeight.w600))),
              ]),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
