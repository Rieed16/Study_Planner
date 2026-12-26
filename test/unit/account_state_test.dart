import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/services/auth_service.dart';
import 'package:study_planner/state/account_state.dart';

import '../helpers/fakes.dart';

void main() {
  group('AccountState & AuthService Unit Tests', () {
    test('AuthService.messageFor mengembalikan pesan error ramah pengguna', () {
      expect(
        AuthService.messageFor(FirebaseAuthException(code: 'wrong-password')),
        'Email atau kata sandi salah.',
      );
      expect(
        AuthService.messageFor(
          FirebaseAuthException(code: 'email-already-in-use'),
        ),
        'Email sudah terdaftar. Silakan masuk.',
      );
      expect(
        AuthService.messageFor(FirebaseAuthException(code: 'weak-password')),
        'Kata sandi terlalu lemah (minimal 6 karakter).',
      );
    });

    test('signIn berhasil menyimpan profil dan FCM token', () async {
      final auth = FakeAuthService();
      final profile = FakeProfileService();
      final messaging = FakeMessagingService(token: 'fcm-abc');
      final accountState = AccountState(
        authService: auth,
        profileService: profile,
        messagingService: messaging,
      );

      final ok = await accountState.signIn(
        email: 'budi@kampus.ac.id',
        password: 'password123',
      );

      expect(ok, true);
      expect(accountState.isLoggedIn, true);
      expect(accountState.email, 'budi@kampus.ac.id');
      await pumpEventQueue();
      expect(profile.store['uid-123']?['fcmToken'], 'fcm-abc');
    });

    test('signIn gagal memetakan FirebaseAuthException ke errorMessage', () async {
      final auth = FakeAuthService()..failWithCode = 'invalid-credential';
      final accountState = AccountState(
        authService: auth,
        profileService: FakeProfileService(),
        messagingService: FakeMessagingService(),
      );

      final ok = await accountState.signIn(
        email: 'budi@kampus.ac.id',
        password: 'salah',
      );

      expect(ok, false);
      expect(accountState.isLoggedIn, false);
      expect(accountState.errorMessage, 'Email atau kata sandi salah.');
    });

    test('signOut menghapus sesi pengguna dan profil', () async {
      final auth = FakeAuthService();
      final accountState = AccountState(
        authService: auth,
        profileService: FakeProfileService(),
        messagingService: FakeMessagingService(),
      );

      await accountState.signIn(
        email: 'budi@kampus.ac.id',
        password: 'password123',
      );
      expect(accountState.isLoggedIn, true);

      await accountState.signOut();
      expect(accountState.isLoggedIn, false);
      expect(accountState.uid, isNull);
      expect(auth.signOutCount, 1);
    });
  });
}
