import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/wallet_notifier.dart';

/// Bottom sheet for submitting a Meal Fund deposit top-up.
class DepositTopupSheet extends ConsumerStatefulWidget {
  const DepositTopupSheet({super.key});

  @override
  ConsumerState<DepositTopupSheet> createState() => _DepositTopupSheetState();
}

class _DepositTopupSheetState extends ConsumerState<DepositTopupSheet> {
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
    Navigator.of(context).pop();
    SnackbarService.showSuccess(context, 'common.submitted_success'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(walletProvider.select((s) => s.isSubmitting));
    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('wallet.deposit_topup'.tr(), style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 16.h),
            AppTextField(
              controller: _amountCtrl,
              labelText: 'wallet.amount_bdt'.tr(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => Validators.positiveAmount(v)?.tr(),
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
    );
  }
}
