import 'dart:io';

import 'package:greenhub_backend/greenhub_backend.dart';
import 'package:shelf/shelf_io.dart' as io;

/// Запуск: `dart run bin/server.dart`.
///
/// Змінні середовища: `HOST` (0.0.0.0), `PORT` (8088), `JWT_SECRET`,
/// `DATA_FILE` (data/db.json).
Future<void> main() async {
  final env = Platform.environment;
  final secret = env['JWT_SECRET'] ?? 'dev-only-secret-change-me';
  if (!env.containsKey('JWT_SECRET')) {
    stderr.writeln('WARNING: JWT_SECRET не задано — використано dev-ключ');
  }
  final store = await Store.open(env['DATA_FILE'] ?? 'data/db.json');
  final handler = buildHandler(store, Jwt(secret));
  final port = int.parse(env['PORT'] ?? '8088');
  final host = env['HOST'] ?? InternetAddress.anyIPv4.address;
  final server = await io.serve(handler, host, port);
  stdout.writeln('GreenHub API: http://${server.address.host}:$port/api');
}
