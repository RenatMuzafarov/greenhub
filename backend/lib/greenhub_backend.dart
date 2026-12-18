/// REST API GreenHub: автентифікація (JWT) і CRUD пристроїв теплиці.
library;

import 'package:greenhub_backend/src/auth_routes.dart';
import 'package:greenhub_backend/src/device_routes.dart';
import 'package:greenhub_backend/src/http_utils.dart';
import 'package:greenhub_backend/src/jwt.dart';
import 'package:greenhub_backend/src/store.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

export 'package:greenhub_backend/src/jwt.dart';
export 'package:greenhub_backend/src/store.dart';

/// Збирає застосунок: маршрути `/api/...` + middleware.
Handler buildHandler(Store store, Jwt jwt) {
  final api = Router(notFoundHandler: (_) => jsonError(404, 'Немає такого'));
  api.get('/health', (Request _) => jsonOk({'status': 'ok'}));
  AuthRoutes(store, jwt).mount(api);
  DeviceRoutes(store).mount(api);

  final protected = const Pipeline()
      .addMiddleware(
        authMiddleware(
          jwt.verify,
          open: {'health', 'auth/register', 'auth/login'},
        ),
      )
      .addHandler(api.call);

  final root = Router()..mount('/api/', protected);
  return const Pipeline()
      .addMiddleware(logRequests())
      .addMiddleware(errorsAsJson())
      .addHandler(root.call);
}
