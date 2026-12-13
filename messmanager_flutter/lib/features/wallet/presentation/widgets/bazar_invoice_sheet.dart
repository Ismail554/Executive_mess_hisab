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

/// Bottom sheet for submitting personal, advance, or mixed bazar invoices.
class BazarInvoiceSheet extends ConsumerStatefulWidget {
  const BazarInvoiceSheet({super.key});

  @override
  ConsumerState<BazarInvoiceSheet> createState() => _BazarInvoiceSheetState();
}

class _BazarInvoiceSheetState extends ConsumerState<BazarInvoiceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _advancePartCtrl = TextEditingController();
  FundingSourceType _source = FundingSourceType.personal;
  String? _selectedAdvanceId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _advancePartCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final totalPoisha = BdtMoneyFormatter.parseToMinor(_amountCtrl.text) ?? 0;
    if (totalPoisha <= 0) return;

    final advPoisha = switch (_source) {
      FundingSourceType.personal => 0,
      FundingSourceType.advance => totalPoisha,
      FundingSourceType.mixed => BdtMoneyFormatter.parseToMinor(_advancePartCtrl.text) ?? 0,
    };
    final perPoisha = totalPoisha - advPoisha;
    if (perPoisha < 0) {
      SnackbarService.showError(context, 'validation.invalid_amount'.tr());
      return;
    }

    final err = await ref.read(walletProvider.notifier).submitBazar(
          title: _titleCtrl.text.trim(),
          originalAmountPoisha: totalPoisha,
          fundingSource: _source,
          advanceId: _selectedAdvanceId,
          advanceAllocatedPoisha: advPoisha,
          personalCreditPoisha: perPoisha,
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
    final advances = ref.watch(walletProvider.select((s) => s.advances));
    final openAdvances = advances.where((a) => a.outstandingPoisha > 0).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('wallet.submit_bazar'.tr(), style: Theme.of(context).textTheme.titleLarge),
              SizedBox(height: 16.h),
              AppTextField(
                controller: _titleCtrl,
                labelText: 'wallet.bazar_title'.tr(),
                validator: (v) => Validators.requiredField(v)?.tr(),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                controller: _amountCtrl,
                labelText: 'wallet.amount_bdt'.tr(),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) => Validators.positiveAmount(v)?.tr(),
              ),
              SizedBox(height: 12.h),
              DropdownButtonFormField<FundingSourceType>(
                initialValue: _source,
                decoration: InputDecoration(labelText: 'wallet.funding_source'.tr()),
                items: [
                  DropdownMenuItem(value: FundingSourceType.personal, child: Text('wallet.source_personal'.tr())),
                  DropdownMenuItem(value: FundingSourceType.advance, child: Text('wallet.source_advance'.tr())),
                  DropdownMenuItem(value: FundingSourceType.mixed, child: Text('wallet.source_mixed'.tr())),
                ],
                onChanged: (v) => setState(() => _source = v ?? FundingSourceType.personal),
              ),
              if (_source != FundingSourceType.personal && openAdvances.isNotEmpty) ...[
                SizedBox(height: 12.h),
                DropdownButtonFormField<String>(
                  initialValue: _selectedAdvanceId ?? openAdvances.first.id,
                  decoration: InputDecoration(labelText: 'wallet.bazar_advances'.tr()),
                  items: openAdvances
                      .map((a) => DropdownMenuItem(value: a.id, child: Text('${a.id} (${BdtMoneyFormatter.formatMinor(a.outstandingPoisha, banglaDigits: false)})')))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedAdvanceId = v),
                ),
              ],
              if (_source == FundingSourceType.mixed) ...[
                SizedBox(height: 12.h),
                AppTextField(
                  controller: _advancePartCtrl,
                  labelText: 'wallet.advance_part'.tr(),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) => Validators.positiveAmount(v)?.tr(),
                ),
              ],
              SizedBox(height: 16.h),
              AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}
