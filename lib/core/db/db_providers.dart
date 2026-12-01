import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:task_flow/core/db/app_database.dart';

part 'db_providers.g.dart';

/// The open database. `main` (and every test) must override it, so there is
/// never an accidental second connection.
@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) =>
    throw UnimplementedError('appDatabaseProvider must be overridden');
