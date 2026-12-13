import '../../../../core/utils/result.dart';
import '../entities/member_home_snapshot.dart';

/// Contract for loading the resident's scoped home snapshot.
abstract interface class HomeRepository {
  Future<Result<MemberHomeSnapshot>> fetchHomeSnapshot({required String messId});
}
