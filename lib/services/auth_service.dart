import '../models/user_model.dart';
import '../models/session_model.dart';
import '../utils/encryption_helper.dart';
import 'hive_service.dart';

class AuthService {
  // Register new user
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final userBox = HiveService.userBox;

      // Check if email already exists
      final existingUser = userBox.values.firstWhere(
        (user) => user.email == email,
        orElse: () => User(
          id: '',
          name: '',
          email: '',
          phone: '',
          passwordHash: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      if (existingUser.id.isNotEmpty) {
        return {'success': false, 'message': 'Email sudah terdaftar'};
      }

      // Hash password
      final hashedPassword = EncryptionHelper.hashPassword(password);

      // Generate user ID and referral code
      final userId = 'U${DateTime.now().millisecondsSinceEpoch}';
      final referralCode = 'BRS${userId.substring(userId.length - 6)}';

      // Create new user
      final newUser = User(
        id: userId,
        name: name,
        email: email,
        phone: phone,
        passwordHash: hashedPassword,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        coins: 0,
        referralCode: referralCode,
      );

      await userBox.add(newUser);

      return {
        'success': true,
        'message': 'Registrasi berhasil',
        'user': newUser,
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final userBox = HiveService.userBox;

      // Find user by email
      final user = userBox.values.firstWhere(
        (user) => user.email == email,
        orElse: () => User(
          id: '',
          name: '',
          email: '',
          phone: '',
          passwordHash: '',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      if (user.id.isEmpty) {
        return {'success': false, 'message': 'Email tidak ditemukan'};
      }

      // Verify password
      if (!EncryptionHelper.verifyPassword(password, user.passwordHash)) {
        return {'success': false, 'message': 'Password salah'};
      }

      // Create session
      final session = await createSession(user.id);

      return {
        'success': true,
        'message': 'Login berhasil',
        'user': user,
        'session': session,
      };
    } catch (e) {
      return {'success': false, 'message': 'Terjadi kesalahan: $e'};
    }
  }

  // Create session
  static Future<Session> createSession(String userId) async {
    final sessionBox = HiveService.sessionBox;

    // Invalidate old sessions
    for (var session in sessionBox.values.where((s) => s.userId == userId)) {
      session.isActive = false;
      await session.save();
    }

    // Create new session
    final token = EncryptionHelper.generateSessionToken(userId);
    final now = DateTime.now();
    final session = Session(
      userId: userId,
      token: token,
      createdAt: now,
      expiresAt: now.add(const Duration(days: 30)),
      isActive: true,
    );

    await sessionBox.add(session);
    return session;
  }

  // Get current session
  static Session? getCurrentSession() {
    final sessionBox = HiveService.sessionBox;

    try {
      final activeSession = sessionBox.values.firstWhere(
        (session) => session.isActive && !session.isExpired,
      );
      return activeSession;
    } catch (e) {
      return null;
    }
  }

  // Get current user
  static User? getCurrentUser() {
    final session = getCurrentSession();
    if (session == null) return null;

    final userBox = HiveService.userBox;
    try {
      return userBox.values.firstWhere((user) => user.id == session.userId);
    } catch (e) {
      return null;
    }
  }

  // Logout
  static Future<void> logout() async {
    final sessionBox = HiveService.sessionBox;

    for (var session in sessionBox.values.where((s) => s.isActive)) {
      session.isActive = false;
      await session.save();
    }
  }

  // Check if user is logged in
  static bool isLoggedIn() {
    return getCurrentSession() != null;
  }
}
