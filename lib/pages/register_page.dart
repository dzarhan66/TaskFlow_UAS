import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final auth = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  final nameFocus = FocusNode();
  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmFocus = FocusNode();

  final hide = true.obs;

  // Proses pendaftaran
  Future<void> register() async {
    if (auth.isLoading.value || !formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await auth.register(
      name: name.text.trim(),
      email: email.text.trim(),
      password: password.text,
    );

    if (success && mounted) {
      Get.offAllNamed(AppRoutes.selectTeam);
    }
  }

  // Widget input dan navigasi Enter
  Widget field(
    String label,
    IconData icon,
    TextEditingController controller,
    FocusNode focus,
    String? Function(String?) validator, {
    FocusNode? next,
    bool secret = false,
    bool toggle = false,
    TextInputType? keyboard,
  }) {
    void submit() {
      if (next != null) {
        next.requestFocus();
      } else {
        register();
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Focus(
        canRequestFocus: false,
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
            submit();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: TextFormField(
          controller: controller,
          focusNode: focus,
          validator: validator,
          keyboardType: keyboard,
          obscureText: secret,
          maxLines: 1,
          textInputAction: next != null
              ? TextInputAction.next
              : TextInputAction.done,
          onEditingComplete: submit,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: Icon(icon, color: AppColors.primary),
            suffixIcon: toggle
                ? IconButton(
                    onPressed: () => hide.toggle(),
                    icon: Icon(
                      secret ? Icons.visibility_off : Icons.visibility,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: formKey,
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 38,
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        Icons.assignment_turned_in,
                        size: 38,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Buat Akun',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Daftar akun TaskFlow'),
                    const SizedBox(height: 24),

                    // Nama lengkap
                    field(
                      'Nama Lengkap',
                      Icons.person_outline,
                      name,
                      nameFocus,
                      (v) =>
                          (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                      next: emailFocus,
                    ),

                    // Email
                    field(
                      'Email',
                      Icons.email_outlined,
                      email,
                      emailFocus,
                      (v) => !GetUtils.isEmail(v?.trim() ?? '')
                          ? 'Email tidak valid'
                          : null,
                      next: passwordFocus,
                      keyboard: TextInputType.emailAddress,
                    ),

                    // Password
                    Obx(
                      () => field(
                        'Password',
                        Icons.lock_outline,
                        password,
                        passwordFocus,
                        (v) =>
                            (v ?? '').length < 6 ? 'Minimal 6 karakter' : null,
                        next: confirmFocus,
                        secret: hide.value,
                        toggle: true,
                      ),
                    ),

                    // Konfirmasi password
                    Obx(
                      () => field(
                        'Konfirmasi Password',
                        Icons.lock_outline,
                        confirm,
                        confirmFocus,
                        (v) =>
                            v != password.text ? 'Password tidak sama' : null,
                        secret: hide.value,
                      ),
                    ),

                    // Tombol daftar
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: auth.isLoading.value ? null : register,
                          child: auth.isLoading.value
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Daftar'),
                        ),
                      ),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Sudah punya akun?'),
                        TextButton(
                          onPressed: () => Get.offAllNamed(AppRoutes.login),
                          child: const Text('Masuk'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in [name, email, password, confirm]) {
      c.dispose();
    }

    for (final f in [nameFocus, emailFocus, passwordFocus, confirmFocus]) {
      f.dispose();
    }

    super.dispose();
  }
}
