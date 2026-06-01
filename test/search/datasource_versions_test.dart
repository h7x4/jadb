import 'package:jadb/search.dart';
import 'package:test/test.dart';

import 'setup_database_connection.dart';

void main() {
  test('Retrieve datasource versions', () async {
    final connection = await setupDatabaseConnection();
    final result = await connection.jadbGetDatasourceVersions();
    expect(result, isNotNull);
  });
}
