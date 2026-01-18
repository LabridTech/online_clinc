import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await initDb();
    return _db!;
  }

  Future<Database> initDb() async {
    sqfliteFfiInit(); // Required for Desktop
    var databaseFactory = databaseFactoryFfi;
    final directory = await getApplicationDocumentsDirectory();
    final path = join(directory.path, "clinic_data.db");

    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 5,
        onCreate: (db, version) async {
          await db.execute(
            "CREATE TABLE users (id INTEGER PRIMARY KEY, username TEXT, password TEXT)",
          );
          await db.execute('''
  CREATE TABLE opd_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER,
    visit_date TEXT,
    visit_type TEXT,
    eye TEXT,
    complaint TEXT,
    diagnosis TEXT,
    prescription TEXT,
    notes TEXT,
    io_pressure TEXT,
    fundus_path TEXT,
    bscan_path TEXT,
    visual_field_path TEXT,
    oct_path TEXT,
    slit_lamp_path TEXT,
    created_at TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients (id) 
  )
''');

          await db.execute('''
  CREATE TABLE surgery_records (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    patient_id INTEGER,
    op_date TEXT,
    surgery_type TEXT,
    surgery_type_detail TEXT, 
    eye TEXT,
    surgeon TEXT,
    anesthesia_type TEXT,
    consent_form_path TEXT,
    pre_op_notes TEXT,
    op_notes TEXT,
    post_op_photos_path TEXT,
    created_at TEXT,
    FOREIGN KEY (patient_id) REFERENCES patients (id) 
  )
''');
          await db.execute(
            "CREATE TABLE patients (id INTEGER PRIMARY KEY, name TEXT, age INTEGER, imagePath TEXT, gender TEXT, phone TEXT, address TEXT, created_at TEXT, is_favorite INTEGER DEFAULT 0)",
          );
          // Add a default user
          await db.insert('users', {'username': 'admin', 'password': '123'});
        },
        onUpgrade: (db, oldVersion, newVersion) async {
          if (oldVersion < 2) {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS opd_records (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                patient_id INTEGER,
                visit_date TEXT,
                complaint TEXT,
                diagnosis TEXT,
                prescription TEXT,
                fundus_path TEXT,
                bscan_path TEXT,
                visual_field_path TEXT,
                notes TEXT,
                FOREIGN KEY (patient_id) REFERENCES patients (id) 
              )
            ''');
            await db.execute('''
              CREATE TABLE IF NOT EXISTS surgery_records (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                patient_id INTEGER,
                op_date TEXT,
                surgery_type TEXT,
                consent_form_path TEXT,
                pre_op_notes TEXT,
                op_notes TEXT,
                post_op_photos_path TEXT,
                FOREIGN KEY (patient_id) REFERENCES patients (id) 
              )
            ''');
          }
          if (oldVersion < 3) {
            // Add new columns to patients table
            try {
              await db.execute("ALTER TABLE patients ADD COLUMN gender TEXT");
            } catch (e) {}
            try {
              await db.execute("ALTER TABLE patients ADD COLUMN phone TEXT");
            } catch (e) {}
            try {
              await db.execute("ALTER TABLE patients ADD COLUMN address TEXT");
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE patients ADD COLUMN created_at TEXT",
              );
            } catch (e) {}

            // User added surgeon, eye, anesthesia_type, created_at to surgery insert.
            try {
              await db.execute(
                "ALTER TABLE surgery_records ADD COLUMN eye TEXT",
              );
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE surgery_records ADD COLUMN surgeon TEXT",
              );
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE surgery_records ADD COLUMN anesthesia_type TEXT",
              );
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE surgery_records ADD COLUMN created_at TEXT",
              );
            } catch (e) {}
          }
          if (oldVersion < 4) {
            // Upgrade opd_records
            try {
              await db.execute(
                "ALTER TABLE opd_records ADD COLUMN visit_type TEXT",
              );
            } catch (e) {}
            try {
              await db.execute("ALTER TABLE opd_records ADD COLUMN eye TEXT");
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE opd_records ADD COLUMN io_pressure TEXT",
              );
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE opd_records ADD COLUMN oct_path TEXT",
              );
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE opd_records ADD COLUMN slit_lamp_path TEXT",
              );
            } catch (e) {}
            try {
              await db.execute(
                "ALTER TABLE opd_records ADD COLUMN created_at TEXT",
              );
            } catch (e) {}
            try {
              await db.execute("ALTER TABLE opd_records ADD COLUMN notes TEXT");
            } catch (e) {}
          }
          if (oldVersion < 5) {
            try {
              await db.execute(
                "ALTER TABLE patients ADD COLUMN is_favorite INTEGER DEFAULT 0",
              );
            } catch (e) {}
          }
        },
      ),
    );
  }

  Future<int> registerUser(String username, String password) async {
    final dbClient = await db;

    // Check if username exists
    var check = await dbClient.query(
      "users",
      where: "username = ?",
      whereArgs: [username],
    );
    if (check.isNotEmpty) return -1; // Indicate user already exists

    return await dbClient.insert("users", {
      "username": username,
      "password": password,
    });
  }

  Future<List<Map<String, dynamic>>> getPatients(serchquery) async {
    final dbClient = await db;
    return await dbClient.query(
      'patients',
      where: 'name LIKE ?',
      whereArgs: ['%$serchquery%'],
    );
  }

  Future<List<Map<String, dynamic>>> getOPDForPatient(int patientId) async {
    final dbClient = await db;
    return await dbClient.query(
      'opd_records',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'visit_date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getSurgeriesForPatient(
    int patientId,
  ) async {
    final dbClient = await db;
    return await dbClient.query(
      'surgery_records',
      where: 'patient_id = ?',
      whereArgs: [patientId],
      orderBy: 'op_date DESC',
    );
  }

  Future<int> getTodaysVisitCount() async {
    final dbClient = await db;
    final now = DateTime.now();
    // Assuming format YYYY-MM-DD
    final today =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final result = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM opd_records WHERE visit_date LIKE '$today%'",
    );
    return result.isNotEmpty ? (result.first.values.first as int?) ?? 0 : 0;
  }

  Future<List<Map<String, dynamic>>> getRecentActivity() async {
    final dbClient = await db;
    return await dbClient.rawQuery('''
      SELECT 
        'OPD' as type,
        opd.id,
        opd.patient_id,
        p.name as patient_name,
        opd.visit_date as date,
        opd.diagnosis as details
      FROM opd_records opd
      JOIN patients p ON opd.patient_id = p.id
      UNION ALL
      SELECT 
        'Surgery' as type,
        s.id,
        s.patient_id,
        p.name as patient_name,
        s.op_date as date,
        s.surgery_type as details
      FROM surgery_records s
      JOIN patients p ON s.patient_id = p.id
      ORDER BY date DESC
      LIMIT 5
    ''');
  }

  Future<List<Map<String, dynamic>>> getFavoritePatients() async {
    final dbClient = await db;
    return await dbClient.query('patients', where: 'is_favorite = 1');
  }

  Future<int> toggleFavorite(int id, bool status) async {
    final dbClient = await db;
    return await dbClient.update(
      'patients',
      {'is_favorite': status ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> getPendingCount() async {
    final dbClient = await db;
    final now = DateTime.now();
    final dateStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final opd = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM opd_records WHERE visit_date > '$dateStr'",
    );
    final surgery = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM surgery_records WHERE op_date > '$dateStr'",
    );

    int opdCount = opd.isNotEmpty ? (opd.first.values.first as int?) ?? 0 : 0;
    int surgeryCount = surgery.isNotEmpty
        ? (surgery.first.values.first as int?) ?? 0
        : 0;

    return opdCount + surgeryCount;
  }

  Future<int> getCompletedCount() async {
    final dbClient = await db;
    final now = DateTime.now();
    final dateStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    final opd = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM opd_records WHERE visit_date <= '$dateStr'",
    );
    final surgery = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM surgery_records WHERE op_date <= '$dateStr'",
    );

    int opdCount = opd.isNotEmpty ? (opd.first.values.first as int?) ?? 0 : 0;
    int surgeryCount = surgery.isNotEmpty
        ? (surgery.first.values.first as int?) ?? 0
        : 0;

    return opdCount + surgeryCount;
  }

  Future<List<Map<String, dynamic>>> getUpcomingSchedule() async {
    final dbClient = await db;
    final now = DateTime.now();
    final dateStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    return await dbClient.rawQuery('''
      SELECT 'OPD' as type, opd.id, opd.patient_id, p.name as patient_name, opd.visit_date as date, opd.diagnosis as details
      FROM opd_records opd JOIN patients p ON opd.patient_id = p.id
      WHERE opd.visit_date >= '$dateStr'
      UNION ALL
      SELECT 'Surgery' as type, s.id, s.patient_id, p.name as patient_name, s.op_date as date, s.surgery_type as details
      FROM surgery_records s JOIN patients p ON s.patient_id = p.id
      WHERE s.op_date >= '$dateStr'
      ORDER BY date ASC
    ''');
  }

  Future<Map<String, dynamic>> getMonthlyReport() async {
    final dbClient = await db;
    final now = DateTime.now();
    final currentMonth = "${now.year}-${now.month.toString().padLeft(2, '0')}";

    final opdMonth = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM opd_records WHERE visit_date LIKE '$currentMonth%'",
    );
    final surgeryMonth = await dbClient.rawQuery(
      "SELECT COUNT(*) FROM surgery_records WHERE op_date LIKE '$currentMonth%'",
    );

    final surgeryTypes = await dbClient.rawQuery(
      "SELECT surgery_type, COUNT(*) as count FROM surgery_records GROUP BY surgery_type",
    );

    return {
      'opd_month': opdMonth.isNotEmpty
          ? (opdMonth.first.values.first as int?) ?? 0
          : 0,
      'surgery_month': surgeryMonth.isNotEmpty
          ? (surgeryMonth.first.values.first as int?) ?? 0
          : 0,
      'surgery_types': surgeryTypes,
    };
  }

  Future<String?> getUsername() async {
    final dbClient = await db;
    final result = await dbClient.query('users', limit: 1);
    if (result.isNotEmpty) {
      return result.first['username'] as String?;
    }
    return null;
  }
}
