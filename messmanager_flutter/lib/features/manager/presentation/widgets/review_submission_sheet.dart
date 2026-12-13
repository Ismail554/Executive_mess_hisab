import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/domain/mess_enums.dart';
import '../../../../core/formatting/bdt_money_formatter.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../wallet/domain/entities/wallet_submission.dart';
import '../state/manager_notifier.dart';

/// Bottom sheet for approving, adjusting-and-approving, clarifying, or rejecting a submission.
class ReviewSubmissionSheet extends ConsumerStatefulWidget {
  const ReviewSubmissionSheet({super.key, required this.submission});

  final WalletSubmission submission;

  @override
  ConsumerState<ReviewSubmissionSheet> createState() => _ReviewSubmissionSheetState();
}

class _ReviewSubmissionSheetState extends ConsumerState<ReviewSubmissionSheet> {
  late final TextEditingController _amountCtrl;
  final _reasonCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _amountCtrl = TextEditingController(text: (widget.submission.originalAmountPoisha / 100).toStringAsFixed(0));
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _decide(String decision) async {
    final approvedPoisha = BdtMoneyFormatter.parseToMinor(_amountCtrl.text);
    final err = await ref.read(managerProvider.notifier).reviewSubmission(
          submission: widget.submission,
          decision: decision,
          approvedAmountPoisha: decision == 'adjustApprove' ? approvedPoisha : null,
          reason: _reasonCtrl.text.trim(),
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
    final isBazar = widget.submission.type == SubmissionType.bazarExpense;

    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.submission.type.name, style: Theme.of(context).textTheme.titleLarge),
          SizedBox(height: 12.h),
          if (isBazar) ...[
            AppTextField(
              controller: _amountCtrl,
              labelText: 'manager.approved_amount'.tr(),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            SizedBox(height: 12.h),
          ],
          AppTextField(controller: _reasonCtrl, labelText: 'manager.reason_label'.tr()),
          SizedBox(height: 16.h),
          AppButton(label: 'manager.approve'.tr(), isLoading: isSubmitting, onPressed: () => _decide('approve')),
          if (isBazar) ...[
            SizedBox(height: 8.h),
            AppButton(
              label: 'manager.adjust_approve'.tr(),
              isOutlined: true,
              isLoading: isSubmitting,
              onPressed: () => _decide('adjustApprove'),
            ),
          ],
          SizedBox(height: 8.h),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting ? null : () => _decide('clarify'),
                  child: Text('manager.clarify'.tr()),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton(
                  onPressed: isSubmitting ? null : () => _decide('reject'),
                  child: Text('manager.reject'.tr()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
