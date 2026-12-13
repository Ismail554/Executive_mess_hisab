import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/wallet_notifier.dart';

/// Bottom sheet for choosing month-end carry forward (default) or refund request.
class RefundChoiceSheet extends ConsumerStatefulWidget {
  const RefundChoiceSheet({super.key});

  @override
  ConsumerState<RefundChoiceSheet> createState() => _RefundChoiceSheetState();
}

class _RefundChoiceSheetState extends ConsumerState<RefundChoiceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountCtrl = TextEditingController();
  RefundChoice _choice = RefundChoice.carryForward;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_choice == RefundChoice.refund && !(_formKey.currentState?.validate() ?? false)) return;
    final poisha = _choice == RefundChoice.refund ? (BdtMoneyFormatter.parseToMinor(_amountCtrl.text) ?? 0) : 0;
    final err = await ref.read(walletProvider.notifier).submitRefundChoice(
          choice: _choice,
          requestedAmountPoisha: poisha,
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
            Text('wallet.refund_choice'.tr(), style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 12.h),
            RadioGroup<RefundChoice>(
              groupValue: _choice,
              onChanged: (v) => setState(() => _choice = v ?? RefundChoice.carryForward),
              child: Column(
                children: [
                  RadioListTile<RefundChoice>(
                    contentPadding: EdgeInsets.zero,
                    value: RefundChoice.carryForward,
                    title: Text('wallet.carry_forward'.tr()),
                  ),
                  RadioListTile<RefundChoice>(
                    contentPadding: EdgeInsets.zero,
                    value: RefundChoice.refund,
                    title: Text('wallet.request_refund'.tr()),
                  ),
                ],
              ),
            ),
            if (_choice == RefundChoice.refund) ...[
              SizedBox(height: 8.h),
              AppTextField(
                controller: _amountCtrl,
                labelText: 'wallet.amount_bdt'.tr(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveAmount(v)?.tr(),
              ),
            ],
            SizedBox(height: 16.h),
            AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
