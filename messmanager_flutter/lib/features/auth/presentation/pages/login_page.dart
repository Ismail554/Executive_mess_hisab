import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../app/config/app_config.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/auth_notifier.dart';

/// Email/password Firebase Auth sign-in screen with debug-only emulator quick-fill.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _fillDemo(String email) {
    _emailController.text = email;
    _passwordController.text = 'password123';
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await ref.read(authProvider.notifier).signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
    if (!mounted) return;
    if (ok) {
      context.go(AppRoutes.home);
      return;
    }
    final errorKey = ref.read(authProvider).errorKey ?? 'errors.unknown';
    SnackbarService.showError(context, errorKey.tr());
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(authProvider.select((s) => s.isSubmitting));
    final theme = Theme.of(context);
    final showDemoButtons = kDebugMode && AppConfig.current.useEmulators;

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.r),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('auth.title'.tr(), style: theme.textTheme.headlineSmall),
                SizedBox(height: 8.h),
                Text('auth.subtitle'.tr(), style: theme.textTheme.bodyMedium),
                SizedBox(height: 24.h),
                AppTextField(
                  controller: _emailController,
                  labelText: 'auth.email_label'.tr(),
                  hintText: 'auth.email_hint'.tr(),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: Icons.email_outlined,
                  validator: (value) => Validators.email(value)?.tr(),
                ),
                SizedBox(height: 16.h),
                AppTextField(
                  controller: _passwordController,
                  labelText: 'auth.password_label'.tr(),
                  hintText: 'auth.password_hint'.tr(),
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.done,
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  ),
                  validator: (value) => Validators.password(value)?.tr(),
                ),
                SizedBox(height: 24.h),
                AppButton(
                  label: 'auth.login_button'.tr(),
                  isLoading: isSubmitting,
                  onPressed: _submit,
                ),
                if (showDemoButtons) ...[
                  SizedBox(height: 16.h),
                  Text('auth.demo_accounts'.tr(), style: theme.textTheme.bodySmall),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _fillDemo('manager@mess.local'),
                          child: Text('auth.demo_manager'.tr()),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _fillDemo('rahim@mess.local'),
                          child: Text('auth.demo_member'.tr()),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
