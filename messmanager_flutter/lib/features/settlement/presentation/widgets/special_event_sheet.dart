import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/formatting/dhaka_date_formatter.dart';
import '../../../../core/utils/snackbar_service.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../state/settlement_notifier.dart';

/// Manager sheet for creating a separate special event / feast pool.
class SpecialEventSheet extends ConsumerStatefulWidget {
  const SpecialEventSheet({super.key});

  @override
  ConsumerState<SpecialEventSheet> createState() => _SpecialEventSheetState();
}

class _SpecialEventSheetState extends ConsumerState<SpecialEventSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DhakaDateFormatter.toDhaka(DateTime.now());
    final dateIso = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final err = await ref.read(settlementProvider.notifier).createEvent(
          title: _titleCtrl.text.trim(),
          dateIso: dateIso,
          notes: _notesCtrl.text.trim(),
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
    final isSubmitting = ref.watch(settlementProvider.select((s) => s.isSubmitting));
    return Padding(
      padding: EdgeInsets.fromLTRB(20.r, 20.r, 20.r, MediaQuery.viewInsetsOf(context).bottom + 20.r),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('settlement.add_special_event'.tr(), style: Theme.of(context).textTheme.titleLarge),
            SizedBox(height: 12.h),
            AppTextField(
              controller: _titleCtrl,
              labelText: 'settlement.event_title'.tr(),
              validator: (v) => Validators.requiredField(v)?.tr(),
            ),
            SizedBox(height: 12.h),
            AppTextField(controller: _notesCtrl, labelText: 'wallet.detail_note'.tr()),
            SizedBox(height: 16.h),
            AppButton(label: 'common.submit'.tr(), isLoading: isSubmitting, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
