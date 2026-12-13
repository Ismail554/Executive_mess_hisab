import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../home/presentation/state/home_notifier.dart';
import '../state/wallet_notifier.dart';

/// Bottom sheet for submitting a Meal Fund deposit top-up with quick amount/method chips.
class DepositTopupSheet extends ConsumerStatefulWidget {
  const DepositTopupSheet({super.key});

  @override
  ConsumerState<DepositTopupSheet> createState() => _DepositTopupSheetState();
}

class _DepositTopupSheetState extends ConsumerState<DepositTopupSheet> {
  static const _quickAmounts = [500, 1000, 2000, 3000];
  static const _methods = ['bKash', 'Nagad', 'Cash', 'Bank'];

  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  final _methodCtrl = TextEditingController(text: 'bKash');
  final _refCtrl = TextEditingController();

  @override
  void dispose() {
    _amountCtrl.dispose();
    _methodCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final poisha = BdtMoneyFormatter.parseToMinor(_amountCtrl.text);
    if (poisha == null || poisha <= 0) return;

    final err = await ref.read(walletProvider.notifier).submitDeposit(
          amountPoisha: poisha,
          paymentMethod: _methodCtrl.text.trim(),
          transferReference: _refCtrl.text.trim(),
        );
    if (!mounted) return;
    if (err != null) {
      SnackbarService.showError(context, err.tr());
      return;
    }
    ref.read(homeProvider.notifier).refresh();
    Navigator.of(context).pop();
    SnackbarService.showSuccess(context, 'common.submitted_success'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(walletProvider.select((s) => s.isSubmitting));
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('wallet.deposit_topup'.tr(), style: theme.textTheme.titleLarge),
              SizedBox(height: 12.h),
              Text('wallet.quick_amounts'.tr(), style: theme.textTheme.labelMedium),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  for (final amount in _quickAmounts)
                    ActionChip(
                      label: Text('৳$amount'),
                      onPressed: () {
                        Haptics.selection();
                        _amountCtrl.text = '$amount';
                      },
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              AppTextField(
                controller: _amountCtrl,
                labelText: 'wallet.amount_bdt'.tr(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveAmount(v)?.tr(),
              ),
              SizedBox(height: 12.h),
              Text('wallet.payment_methods'.tr(), style: theme.textTheme.labelMedium),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 6.h,
                children: [
                  for (final method in _methods)
                    ChoiceChip(
                      label: Text(method),
                      selected: _methodCtrl.text == method,
                      onSelected: (_) {
                        Haptics.selection();
                        setState(() => _methodCtrl.text = method);
                      },
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              AppTextField(
                controller: _methodCtrl,
                labelText: 'wallet.payment_method'.tr(),
                validator: (v) => Validators.requiredField(v)?.tr(),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                controller: _refCtrl,
                labelText: 'wallet.transfer_ref'.tr(),
              ),
              SizedBox(height: 16.h),
              AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
