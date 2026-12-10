import 'package:flutter_application_rest_for_more/services/backup/supabase_connection.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('without keys, backup is off and nothing crashes', () async {
    final connection = SupabaseConnection.instance;

    expect(connection.isConfigured, isFalse);
    await connection.start();
    expect(connection.isReady, isFalse);
  });
}
