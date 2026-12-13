import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/manager_notifier.dart';

class IssueAdvanceSheet extends ConsumerStatefulWidget {
  const IssueAdvanceSheet({super.key});

  @override
  ConsumerState<IssueAdvanceSheet> createState() => _IssueAdvanceSheetState();
}

class _IssueAdvanceSheetState extends ConsumerState<IssueAdvanceSheet> {
  final _formKey = GlobalKey<FormState>();
  final _memberCtrl = TextEditingController(text: 'u_farhan');
  final _amountCtrl = TextEditingController();

  @override
  void dispose() {
    _memberCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final poisha = BdtMoneyFormatter.parseToMinor(_amountCtrl.text) ?? 0;
    final err = await ref.read(managerProvider.notifier).issueAdvance(
          memberUid: _memberCtrl.text.trim(),
          amountPoisha: poisha,
        );
    if (!mounted) return;
    if (err != null) {
      SnackbarService.showError(context, err.tr());
      return;
    }
    Navigator.of(context).pop();
    SnackbarService.showSuccess(context, 'common.updated_success'.tr());
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(managerProvider.select((s) => s.isSubmitting));
    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('manager.issue_advance'.tr(), style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 16.h),
            AppTextField(
              controller: _memberCtrl,
              labelText: 'manager.member_uid'.tr(),
              validator: (v) => Validators.requiredField(v)?.tr(),
            ),
            SizedBox(height: 12.h),
            AppTextField(
              controller: _amountCtrl,
              labelText: 'wallet.amount_bdt'.tr(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) => Validators.positiveAmount(v)?.tr(),
            ),
            SizedBox(height: 16.h),
            AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
