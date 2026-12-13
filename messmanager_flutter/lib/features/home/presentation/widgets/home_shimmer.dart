import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_shimmer.dart';

/// Skeleton placeholder shown while [HomePage] loads the member snapshot.
class HomeShimmer extends StatelessWidget {
  const HomeShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        AppShimmerBox(height: 112.h, borderRadius: 16.r),
        SizedBox(height: 12.h),
        AppShimmerBox(height: 112.h, borderRadius: 16.r),
        SizedBox(height: 12.h),
        AppShimmerBox(height: 92.h, borderRadius: 16.r),
      ],
    );
  }
}
