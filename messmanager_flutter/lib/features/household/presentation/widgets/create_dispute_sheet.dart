import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/household_notifier.dart';

class CreateDisputeSheet extends ConsumerStatefulWidget {
  const CreateDisputeSheet({super.key});

  @override
  ConsumerState<CreateDisputeSheet> createState() => _CreateDisputeSheetState();
}

class _CreateDisputeSheetState extends ConsumerState<CreateDisputeSheet> {
  final _formKey = GlobalKey<FormState>();
  final _subjectCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final err = await ref.read(householdProvider.notifier).createDispute(
          subject: _subjectCtrl.text.trim(),
          description: _descCtrl.text.trim(),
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
    final isSubmitting = ref.watch(householdProvider.select((s) => s.isSubmitting));
    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('household.raise_dispute'.tr(), style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 16.h),
            AppTextField(
              controller: _subjectCtrl,
              labelText: 'household.subject'.tr(),
              validator: (v) => Validators.requiredField(v)?.tr(),
            ),
            SizedBox(height: 12.h),
            AppTextField(
              controller: _descCtrl,
              labelText: 'household.description'.tr(),
              validator: (v) => Validators.requiredField(v)?.tr(),
            ),
            SizedBox(height: 16.h),
            AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
