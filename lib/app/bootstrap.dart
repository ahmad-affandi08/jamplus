import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../core/database/app_database.dart';
import '../core/database/database_constants.dart';
import '../core/time/jakarta_time.dart';

Future<AppDatabase> bootstrap() async {
  JakartaTime.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final String documentsPath = (await getApplicationDocumentsDirectory()).path;
  final String databasePath = p.join(
    documentsPath,
    DatabaseConstants.databaseFileName,
  );
  return AppDatabase.open(path: databasePath);
}
