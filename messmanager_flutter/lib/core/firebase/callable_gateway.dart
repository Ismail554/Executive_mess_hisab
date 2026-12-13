import 'package:cloud_functions/cloud_functions.dart';
import 'package:uuid/uuid.dart';
import '../errors/app_exception.dart';
import '../errors/error_mapper.dart';

/// Contract for invoking authoritative server-side V4 commands.
abstract interface class CallableGateway {
  Future<Map<String, dynamic>> call(
    String functionName, {
    required String messId,
    Map<String, dynamic> payload = const <String, dynamic>{},
    String? idempotencyKey,
  });
}

/// Production [CallableGateway] backed by [FirebaseFunctions] with automatic UUID idempotency keys.
class FirebaseCallableGateway implements CallableGateway {
  FirebaseCallableGateway({FirebaseFunctions? functions, Uuid? uuid})
      : _functions = functions ?? FirebaseFunctions.instance,
        _uuid = uuid ?? const Uuid();

  final FirebaseFunctions _functions;
  final Uuid _uuid;

  @override
  Future<Map<String, dynamic>> call(
    String functionName, {
    required String messId,
    Map<String, dynamic> payload = const <String, dynamic>{},
    String? idempotencyKey,
  }) async {
    try {
      final callable = _functions.httpsCallable(functionName);
      final response = await callable.call<dynamic>(<String, dynamic>{
        'messId': messId,
        'idempotencyKey': idempotencyKey ?? _uuid.v4(),
        ...payload,
      });

      final data = response.data;
      if (data == null) return const <String, dynamic>{};
      if (data is Map) return Map<String, dynamic>.from(data);
      throw const ParseException('Expected a map response from callable function.');
    } on FirebaseFunctionsException catch (e) {
      throw ErrorMapper.fromFunctionsException(e);
    } on AppException {
      rethrow;
    } on Object catch (e) {
      throw ErrorMapper.fromObject(e);
    }
  }
}
