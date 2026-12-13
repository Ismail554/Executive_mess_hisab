import 'app/bootstrap.dart';
import 'app/config/environment.dart';

Future<void> main() async {
  await bootstrap(Environment.dev);
}
