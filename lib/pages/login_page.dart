import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../routes/app_routes.dart';
import '../utils/app_colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final auth = Get.find<AuthController>();
  final formKey = GlobalKey<FormState>();

  final email = TextEditingController();
  final password = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final hide = true.obs;

  // Proses login
  Future<void> login() async {
    if (auth.isLoading.value || !formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    final success = await auth.login(
      email: email.text.trim(),
      password: password.text,
    );

    if (success && mounted) {
      Get.offAllNamed(AppRoutes.selectTeam);
    }
  }

  // Menangani tombol Enter
  Widget enterField(Widget child, VoidCallback action) {
    return Focus(
      canRequestFocus: false,
      onKeyEvent: (node, event) {
        if (event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
          action();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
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
                      radius: 40,
                      backgroundColor: AppColors.primary,
                      child: Icon(
                        Icons.assignment_turned_in,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Selamat Datang',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('Masuk ke akun TaskFlow'),
                    const SizedBox(height: 24),

                    // Email
                    enterField(
                      TextFormField(
                        controller: email,
                        focusNode: emailFocus,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onEditingComplete: () => passwordFocus.requestFocus(),
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) => !GetUtils.isEmail(v?.trim() ?? '')
                            ? 'Email tidak valid'
                            : null,
                      ),
                      () => passwordFocus.requestFocus(),
                    ),

                    const SizedBox(height: 16),

                    // Password
                    Obx(
                      () => enterField(
                        TextFormField(
                          controller: password,
                          focusNode: passwordFocus,
                          obscureText: hide.value,
                          textInputAction: TextInputAction.done,
                          onEditingComplete: login,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () => hide.toggle(),
                              icon: Icon(
                                hide.value
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              (v ?? '').isEmpty ? 'Password wajib diisi' : null,
                        ),
                        login,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Tombol masuk
                    Obx(
                      () => SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: auth.isLoading.value ? null : login,
                          child: auth.isLoading.value
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Masuk'),
                        ),
                      ),
                    ),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Belum punya akun?'),
                        TextButton(
                          onPressed: () => Get.toNamed(AppRoutes.register),
                          child: const Text('Daftar'),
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
    email.dispose();
    password.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.dispose();
  }
}
