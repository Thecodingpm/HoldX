import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_profile.dart';
import '../models/streak.dart';
import '../models/daily_check_in.dart';
import '../models/urge_event.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('holdx.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4, // V4: Added future_self_messages and emergency_locks
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // V1 → V2: Add smart onboarding columns
      await db.execute('ALTER TABLE user_profiles ADD COLUMN archetype TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN attempt_count INTEGER');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN longest_streak TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN time_triggers TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN emotional_triggers TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN location_triggers TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN mental_health TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN support_level TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN biggest_fear TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN check_in_style TEXT');
      await db.execute('ALTER TABLE user_profiles ADD COLUMN timer_start_date TEXT');
    }
    
    if (oldVersion < 3) {
      // V2 → V3: Drop old blocked_sites, create new comprehensive tables
      await db.execute('DROP TABLE IF EXISTS blocked_sites');
      
      // New blocked_websites table
      await db.execute('''\n        CREATE TABLE blocked_websites(\n          id TEXT PRIMARY KEY,\n          domain TEXT NOT NULL,\n          include_subdomains INTEGER NOT NULL DEFAULT 1,\n          created_at INTEGER NOT NULL,\n          user_note TEXT,\n          is_premium_category INTEGER NOT NULL DEFAULT 0,\n          enabled INTEGER NOT NULL DEFAULT 1\n        )\n      ''');
      
      // Blocking schedules table
      await db.execute('''\n        CREATE TABLE blocking_schedules(\n          id TEXT PRIMARY KEY,\n          website_id TEXT NOT NULL,\n          schedule_type TEXT NOT NULL,\n          days_of_week TEXT,\n          start_time TEXT,\n          end_time TEXT,\n          enabled INTEGER NOT NULL DEFAULT 1,\n          FOREIGN KEY (website_id) REFERENCES blocked_websites(id) ON DELETE CASCADE\n        )\n      ''');
      
      // Block attempts table
      await db.execute('''\n        CREATE TABLE block_attempts(\n          id TEXT PRIMARY KEY,\n          website_id TEXT NOT NULL,\n          url TEXT NOT NULL,\n          timestamp INTEGER NOT NULL,\n          unlocked INTEGER NOT NULL DEFAULT 0,\n          emotion_tag TEXT,\n          unlock_duration_minutes INTEGER,\n          FOREIGN KEY (website_id) REFERENCES blocked_websites(id) ON DELETE CASCADE\n        )\n      ''');
    }
    
    if (oldVersion < 4) {
      // V3 → V4: Add future_self_messages and emergency_locks tables
      await db.execute('''
        CREATE TABLE IF NOT EXISTS future_self_messages(
          id TEXT PRIMARY KEY,
          textMessage TEXT,
          audioFilePath TEXT,
          createdAt TEXT NOT NULL,
          lastPlayedAt TEXT
        )
      ''');
      
      await db.execute('''
        CREATE TABLE IF NOT EXISTS emergency_locks(
          id TEXT PRIMARY KEY,
          websiteIds TEXT NOT NULL,
          startTime TEXT NOT NULL,
          durationMinutes INTEGER NOT NULL,
          isActive INTEGER NOT NULL DEFAULT 1
        )
      ''');
    }
  }

  Future<void> _createDB(Database db, int version) async {
    // User Profile Table (v2 with smart onboarding fields)
    await db.execute('''
      CREATE TABLE user_profiles(
        id TEXT PRIMARY KEY,
        goal TEXT NOT NULL,
        journey_duration TEXT NOT NULL,
        triggers TEXT NOT NULL,
        previous_attempts INTEGER NOT NULL,
        check_in_time TEXT NOT NULL,
        created_at TEXT NOT NULL,
        archetype TEXT,
        attempt_count INTEGER,
        longest_streak TEXT,
        time_triggers TEXT,
        emotional_triggers TEXT,
        location_triggers TEXT,
        mental_health TEXT,
        support_level TEXT,
        biggest_fear TEXT,
        check_in_style TEXT,
        timer_start_date TEXT
      )
    ''');

    // Streak Table
    await db.execute('''
      CREATE TABLE streaks(
        id TEXT PRIMARY KEY,
        start_date TEXT NOT NULL,
        current_days INTEGER NOT NULL,
        longest_days INTEGER NOT NULL,
        total_clean_days INTEGER NOT NULL,
        is_active INTEGER NOT NULL
      )
    ''');

    // Daily Check-ins Table
    await db.execute('''
      CREATE TABLE daily_check_ins(
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        mood_rating INTEGER NOT NULL,
        day_status TEXT NOT NULL,
        note TEXT
      )
    ''');

    // Urge Events Table
    await db.execute('''
      CREATE TABLE urge_events(
        id TEXT PRIMARY KEY,
        timestamp TEXT NOT NULL,
        coping_strategy TEXT NOT NULL,
        completed INTEGER NOT NULL,
        trigger_category TEXT
      )
    ''');

    // Blocked Websites Table (v3 - comprehensive)
    await db.execute('''
      CREATE TABLE blocked_websites(
        id TEXT PRIMARY KEY,
        domain TEXT NOT NULL,
        include_subdomains INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL,
        user_note TEXT,
        is_premium_category INTEGER NOT NULL DEFAULT 0,
        enabled INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Blocking Schedules Table (v3)
    await db.execute('''
      CREATE TABLE blocking_schedules(
        id TEXT PRIMARY KEY,
        website_id TEXT NOT NULL,
        schedule_type TEXT NOT NULL,
        days_of_week TEXT,
        start_time TEXT,
        end_time TEXT,
        enabled INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (website_id) REFERENCES blocked_websites(id) ON DELETE CASCADE
      )
    ''');

    // Block Attempts Table (v3)
    await db.execute('''
      CREATE TABLE block_attempts(
        id TEXT PRIMARY KEY,
        website_id TEXT NOT NULL,
        url TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        unlocked INTEGER NOT NULL DEFAULT 0,
        emotion_tag TEXT,
        unlock_duration_minutes INTEGER,
        FOREIGN KEY (website_id) REFERENCES blocked_websites(id) ON DELETE CASCADE
      )
    ''');

    // Future Self Messages Table (v4)
    await db.execute('''
      CREATE TABLE future_self_messages(
        id TEXT PRIMARY KEY,
        textMessage TEXT,
        audioFilePath TEXT,
        createdAt TEXT NOT NULL,
        lastPlayedAt TEXT
      )
    ''');

    // Emergency Locks Table (v4)
    await db.execute('''
      CREATE TABLE emergency_locks(
        id TEXT PRIMARY KEY,
        websiteIds TEXT NOT NULL,
        startTime TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1
      )
    ''');
  }

  // User Profile Operations
  Future<void> saveUserProfile(UserProfile profile) async {
    final db = await database;
    await db.insert(
      'user_profiles',
      profile.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserProfile?> getUserProfile() async {
    final db = await database;
    final maps = await db.query('user_profiles', limit: 1);
    if (maps.isEmpty) return null;
    return UserProfile.fromJson(maps.first);
  }

  // Streak Operations
  Future<void> saveStreak(Streak streak) async {
    final db = await database;
    await db.insert(
      'streaks',
      streak.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Streak?> getCurrentStreak() async {
    final db = await database;
    final maps = await db.query(
      'streaks',
      where: 'is_active = ?',
      whereArgs: [1],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Streak.fromJson(maps.first);
  }

  // Daily Check-in Operations
  Future<void> saveDailyCheckIn(DailyCheckIn checkIn) async {
    final db = await database;
    await db.insert(
      'daily_check_ins',
      checkIn.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<DailyCheckIn?> getTodayCheckIn() async {
    final db = await database;
    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    
    final maps = await db.query(
      'daily_check_ins',
      where: 'date >= ?',
      whereArgs: [startOfDay.toIso8601String()],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return DailyCheckIn.fromJson(maps.first);
  }

  Future<List<DailyCheckIn>> getCheckIns({int days = 30}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    final maps = await db.query(
      'daily_check_ins',
      where: 'date >= ?',
      whereArgs: [cutoffDate.toIso8601String()],
      orderBy: 'date DESC',
    );
    return maps.map((map) => DailyCheckIn.fromJson(map)).toList();
  }

  // Alias for getCheckIns (used by notification service)
  Future<List<DailyCheckIn>> getDailyCheckIns({int days = 30}) async {
    return getCheckIns(days: days);
  }

  // Urge Event Operations
  Future<void> saveUrgeEvent(UrgeEvent event) async {
    final db = await database;
    await db.insert(
      'urge_events',
      event.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<UrgeEvent>> getUrgeEvents({int days = 7}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    final maps = await db.query(
      'urge_events',
      where: 'timestamp >= ?',
      whereArgs: [cutoffDate.toIso8601String()],
      orderBy: 'timestamp DESC',
    );
    return maps.map((map) => UrgeEvent.fromJson(map)).toList();
  }

  // Website Blocking Operations
  Future<void> saveBlockedWebsite(Map<String, dynamic> website) async {
    final db = await database;
    await db.insert(
      'blocked_websites',
      website,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getBlockedWebsites() async {
    final db = await database;
    return await db.query('blocked_websites', orderBy: 'created_at DESC');
  }

  Future<Map<String, dynamic>?> getBlockedWebsite(String id) async {
    final db = await database;
    final maps = await db.query(
      'blocked_websites',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return maps.first;
  }

  Future<void> deleteBlockedWebsite(String id) async {
    final db = await database;
    await db.delete(
      'blocked_websites',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateBlockedWebsite(String id, Map<String, dynamic> updates) async {
    final db = await database;
    await db.update(
      'blocked_websites',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Blocking Schedule Operations
  Future<void> saveBlockingSchedule(Map<String, dynamic> schedule) async {
    final db = await database;
    await db.insert(
      'blocking_schedules',
      schedule,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getSchedulesForWebsite(String websiteId) async {
    final db = await database;
    return await db.query(
      'blocking_schedules',
      where: 'website_id = ?',
      whereArgs: [websiteId],
    );
  }

  Future<void> deleteSchedulesForWebsite(String websiteId) async {
    final db = await database;
    await db.delete(
      'blocking_schedules',
      where: 'website_id = ?',
      whereArgs: [websiteId],
    );
  }

  // Block Attempt Operations
  Future<void> saveBlockAttempt(Map<String, dynamic> attempt) async {
    final db = await database;
    await db.insert(
      'block_attempts',
      attempt,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Map<String, dynamic>>> getBlockAttempts({int days = 7}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    return await db.query(
      'block_attempts',
      where: 'timestamp >= ?',
      whereArgs: [cutoffDate.millisecondsSinceEpoch],
      orderBy: 'timestamp DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getBlockAttemptsForWebsite(String websiteId, {int days = 7}) async {
    final db = await database;
    final cutoffDate = DateTime.now().subtract(Duration(days: days));
    
    return await db.query(
      'block_attempts',
      where: 'website_id = ? AND timestamp >= ?',
      whereArgs: [websiteId, cutoffDate.millisecondsSinceEpoch],
      orderBy: 'timestamp DESC',
    );
  }

  // Future Self Message Operations
  Future<void> saveFutureSelfMessage(Map<String, dynamic> message) async {
    final db = await database;
    await db.insert(
      'future_self_messages',
      message,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getFutureSelfMessage() async {
    final db = await database;
    final results = await db.query(
      'future_self_messages',
      limit: 1,
      orderBy: 'createdAt DESC',
    );
    return results.isNotEmpty ? results.first : null;
  }

  // Emergency Lock Operations
  Future<void> saveEmergencyLock(Map<String, dynamic> lock) async {
    final db = await database;
    await db.insert(
      'emergency_locks',
      lock,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, dynamic>?> getActiveEmergencyLock() async {
    final db = await database;
    final results = await db.query(
      'emergency_locks',
      where: 'isActive = ?',
      whereArgs: [1],
      orderBy: 'startTime DESC',
      limit: 1,
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<void> updateEmergencyLock(String id, Map<String, dynamic> updates) async {
    final db = await database;
    await db.update(
      'emergency_locks',
      updates,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
