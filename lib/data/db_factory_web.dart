import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

// Runs sqlite3.wasm (in web/) on the main thread, so no shared worker file
// (sqflite_sw.js) is needed.
DatabaseFactory getDbFactory() => databaseFactoryFfiWebNoWebWorker;
