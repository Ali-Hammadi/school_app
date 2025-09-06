import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:tfouki/core/utils/colors/app_colors.dart';
import 'package:tfouki/features/auth/presentation/widgets/custom_button.dart';
import 'package:tfouki/features/auth/presentation/widgets/custom_text_field.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  LoginScreenState createState() => LoginScreenState();
}

class LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailC = TextEditingController();
  final TextEditingController _passwordC = TextEditingController();

  bool _obscurePass = true;

  @override
  void dispose() {
    _emailC.dispose();
    _passwordC.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    context.read<AuthCubit>().login(
      email: _emailC.text.trim(),
      password: _passwordC.text,
    );
  }

  Future<void> _showErrorDialog(String message) async {
    if (!mounted) return;
    // عرض Dialogue لرسالة الخطأ (يدعم نص طويل)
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0),
              child: BlocConsumer<AuthCubit, AuthState>(
                listener: (context, state) async {
                  if (state is AuthAuthenticated) {
                    if (!mounted) return;
                    // استبدال هنا: نزيل كل الـ routes السابقة بحيث لا يمكن العودة لشاشة الدخول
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

                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'assets/images/app_logo/logo_without_bg.png',
                          width: 300.0,
                        ),
                        const SizedBox(height: 12),

                        // البريد الإلكتروني
                        CustomTextField(
                          controller: _emailC,
                          label: "البريد الإلكتروني",
                          prefixIcon: const Icon(Icons.mail_outlined),
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) {
                              return "أدخل البريد الإلكتروني";
                            }
                            if (!v.contains('@')) {
                              return "بريد إلكتروني غير صالح";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),

                        // كلمة المرور
                        CustomTextField(
                          controller: _passwordC,
                          label: "كلمة المرور",
                          prefixIcon: const Icon(Icons.lock_outline),
                          // نقلنا padding و constraints لتقليل ارتفاع الـ IconButton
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
                              return "الحد الأدنى 6 أحرف";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 18),

                        // زر الدخول -- يعرض مؤشر التحميل بجانب النص عند اللزوم
                        CustomButton(
                          label: "دخول",
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),

                        const SizedBox(height: 8),

                        // الانتقال إلى شاشة التسجيل
                        TextButton(
                          onPressed: () =>
                              Navigator.pushNamed(context, '/RegisterScreen'),
                          child: const Text("لا تملك حساب؟ سجّل الآن"),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
