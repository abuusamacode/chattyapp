import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._();

  DatabaseService._();

  late final FirebaseDatabase database;

  Future<void> initialize({String? databaseURL}) async {
    // CRITICAL: Create the instance first, THEN set persistence on it
    // setPersistenceEnabled must be called before any database operations
    database = FirebaseDatabase.instanceFor(
        app: Firebase.app(), databaseURL: databaseURL);

    // Set persistence settings immediately after instance creation
    // This must happen before any read/write operations
    database.setPersistenceEnabled(true);
    database.setPersistenceCacheSizeBytes(30 * 1024 * 1024); // 30MB
  }
}
