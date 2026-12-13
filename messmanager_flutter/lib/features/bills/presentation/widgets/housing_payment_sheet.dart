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
import '../state/bills_notifier.dart';

/// Bottom sheet for submitting a Housing Fund payment with quick payment method chips.
class HousingPaymentSheet extends ConsumerStatefulWidget {
  const HousingPaymentSheet({super.key, this.billId = '', this.suggestedPoisha = 0});

  final String billId;
  final int suggestedPoisha;

  @override
  ConsumerState<HousingPaymentSheet> createState() => _HousingPaymentSheetState();
}

class _HousingPaymentSheetState extends ConsumerState<HousingPaymentSheet> {
  static const _methods = ['bKash', 'Nagad', 'Bank Transfer', 'Cash'];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountCtrl;
  final _methodCtrl = TextEditingController(text: 'Bank Transfer');
  final _refCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.suggestedPoisha > 0 ? (widget.suggestedPoisha / 100).toStringAsFixed(0) : '';
    _amountCtrl = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _methodCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final poisha = BdtMoneyFormatter.parseToMinor(_amountCtrl.text) ?? 0;
    if (poisha <= 0) return;

    final err = await ref.read(billsProvider.notifier).submitPayment(
          billId: widget.billId,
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
    final isSubmitting = ref.watch(billsProvider.select((s) => s.isSubmitting));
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
              Text('bills.pay_housing'.tr(), style: theme.textTheme.titleLarge),
              SizedBox(height: 16.h),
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
              AppTextField(controller: _refCtrl, labelText: 'wallet.transfer_ref'.tr()),
              SizedBox(height: 16.h),
              AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
