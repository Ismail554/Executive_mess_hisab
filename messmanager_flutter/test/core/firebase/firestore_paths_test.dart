import 'package:flutter_test/flutter_test.dart';
import 'package:messmanager/core/firebase/firestore_paths.dart';

void main() {
  group('FirestorePaths', () {
    test('builds exact V4 mess and cycle subcollection paths', () {
      expect(FirestorePaths.membershipDoc('m1', 'u1'), 'messes/m1/memberships/u1');
      expect(FirestorePaths.memberViewDoc('m1', 'u1'), 'messes/m1/memberViews/u1');
      expect(FirestorePaths.sharedBazarViewsCol('m1'), 'messes/m1/sharedBazarViews');
      expect(FirestorePaths.mealOrdersCol('m1', '2026-12'), 'messes/m1/billingCycles/2026-12/mealOrders');
      expect(
        FirestorePaths.financialSummaryDoc('m1', '2026-12'),
        'messes/m1/billingCycles/2026-12/financialSummary/current',
      );
    });
  });
}
