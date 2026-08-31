import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ReportsExportDataSource {
  const ReportsExportDataSource();

  Future<File> writeCsv({
    required String fileName,
    required String csvContent,
  }) async {
    final Directory directory = await getTemporaryDirectory();
    final File file = File(p.join(directory.path, fileName));
    return file.writeAsString(csvContent);
  }
}
