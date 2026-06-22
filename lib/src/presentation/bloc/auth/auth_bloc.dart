import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService = AuthService.instance;

  AuthBloc() : super(AuthInitial()) {
    on<CheckLoginStatus>(_onCheckLoginStatus);
    on<LoginWithGoogle>(_onLoginWithGoogle);
    on<LoginWithFacebook>(_onLoginWithFacebook);
    on<Logout>(_onLogout);
    on<ContinueAsGuest>(_onContinueAsGuest);
  }

  Future<void> _onCheckLoginStatus(CheckLoginStatus event, Emitter<AuthState> emit) async {
    final bool loggedIn = await _authService.isLoggedIn();
    if (loggedIn) {
      final user = await _authService.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user));
      } else {
        emit(Unauthenticated());
      }
    } else {
      emit(Unauthenticated());
    }
  }

  Future<void> _onLoginWithGoogle(LoginWithGoogle event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final account = await _authService.signInWithGoogle();
      if (account != null) {
        final userData = {
          'id': account.id,
          'displayName': account.displayName,
          'email': account.email,
          'photoUrl': account.photoUrl,
          'isGuest': false,
        };
        emit(Authenticated(userData));
      } else {
        emit(const AuthError('فشل تسجيل الدخول بـ Google. يرجى التأكد من بصمة SHA وإعدادات Firebase.'));
      }
    } catch (e) {
      emit(AuthError('حدث خطأ: ${e.toString()}'));
    }
  }

  Future<void> _onLoginWithFacebook(LoginWithFacebook event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await _authService.signInWithFacebook();
      if (result != null && result.user != null) {
        final userData = {
          'id': result.user!.uid,
          'displayName': result.user!.displayName ?? '',
          'email': result.user!.email ?? '',
          'photoUrl': result.user!.photoURL ?? '',
          'isGuest': false,
        };
        emit(Authenticated(userData));
      } else {
        emit(const AuthError('فشل تسجيل الدخول بـ Facebook. يرجى التأكد من إعدادات Firebase.'));
      }
    } catch (e) {
      emit(AuthError('حدث خطأ: ${e.toString()}'));
    }
  }

  Future<void> _onLogout(Logout event, Emitter<AuthState> emit) async {
    await _authService.signOut();
    emit(Unauthenticated());
  }

  Future<void> _onContinueAsGuest(ContinueAsGuest event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final guestData = {
      'id': 'guest_${DateTime.now().millisecondsSinceEpoch}',
      'displayName': 'ضيف كود ماستر',
      'email': 'guest@codemaster.com',
      'photoUrl': null,
      'isGuest': true,
    };
    await prefs.setBool('is_logged_in', true);
    // Note: In a real app we might want to save guestData too
    emit(Authenticated(guestData));
  }
}
