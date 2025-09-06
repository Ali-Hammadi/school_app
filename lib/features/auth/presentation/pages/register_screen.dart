import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/core/utils/colors/app_colors.dart';
import 'package:tfouki/features/auth/presentation/widgets/custom_button.dart';
import 'package:tfouki/features/auth/presentation/widgets/custom_text_field.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  RegisterScreenState createState() => RegisterScreenState();
}

class RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _firstC = TextEditingController();
  final TextEditingController _lastC = TextEditingController();
  final TextEditingController _emailC = TextEditingController();
  final TextEditingController _passC = TextEditingController();
  final TextEditingController _confirmPassC = TextEditingController();

  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _firstC.dispose();
    _lastC.dispose();
    _emailC.dispose();
    _passC.dispose();
    _confirmPassC.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    context.read<AuthCubit>().register(
      firstName: _firstC.text.trim(),
      lastName: _lastC.text.trim(),
      email: _emailC.text.trim(),
      password: _passC.text,
    );
  }

  Future<void> _showErrorDialog(String message) async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('خطأ'),
        content: SingleChildScrollView(
          child: Text(message, textAlign: TextAlign.start),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [AppColors.lightBackground, AppColors.lightPrimary],
            ),
          ),
          child: BlocConsumer<AuthCubit, AuthState>(
            listener: (context, state) async {
              if (state is AuthAuthenticated) {
                if (!mounted) return;
                // استبدال هنا: نزيل كل الـ routes السابقة بحيث لا يمكن العودة لشاشات التسجيل/الدخول
                await Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/home',
                  (route) => false,
                );
              } else if (state is AuthFailure) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.message,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    duration: const Duration(seconds: 3),
                  ),
                );
                await _showErrorDialog(state.message);
              }
            },
            builder: (context, state) {
              final bool isLoading = state is AuthLoading;

              return SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 16),
                        Image.asset(
                          'assets/images/app_logo/logo_without_bg.png',
                          width: 300.0,
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          controller: _firstC,
                          label: "الاسم",
                          validator: (v) =>
                              (v == null || v.isEmpty) ? "أدخل الاسم" : null,
                        ),
                        const SizedBox(height: 12),

                        CustomTextField(
                          controller: _lastC,
                          label: "الكنية",
                          validator: (v) =>
                              (v == null || v.isEmpty) ? "أدخل الكنية" : null,
                        ),
                        const SizedBox(height: 12),

                        CustomTextField(
                          controller: _emailC,
                          label: "البريد",
                          prefixIcon: const Icon(Icons.mail_outlined),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) return "أدخل البريد";
                            if (!v.contains('@')) return "بريد غير صالح";
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // حقل كلمة المرور مع زر إظهار/إخفاء
                        CustomTextField(
                          controller: _passC,
                          label: "كلمة المرور",
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              setState(() {
                                _obscurePass = !_obscurePass;
                              });
                            },
                            icon: Icon(
                              _obscurePass
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                          obscure: _obscurePass,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "أدخل كلمة المرور";
                            }
                            if (v.length < 6) {
                              return "كلمة قصيرة";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // حقل تأكيد كلمة المرور مع زر إظهار/إخفاء
                        CustomTextField(
                          controller: _confirmPassC,
                          label: "تأكيد كلمة المرور",
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () {
                              setState(() {
                                _obscureConfirm = !_obscureConfirm;
                              });
                            },
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                          ),
                          obscure: _obscureConfirm,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "أعد إدخال كلمة المرور";
                            }
                            if (v != _passC.text) {
                              return "كلمة المرور غير متطابقة";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        CustomButton(
                          label: "سجّل",
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),

                        const SizedBox(height: 8),

                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(
                            context,
                            '/LoginScreen',
                          ),
                          child: const Text("لديك حساب بالفعل؟ سجّل دخول"),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
