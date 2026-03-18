import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/models/instagram_user.dart';

// Events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatus extends AuthEvent {}

class AuthLoginRequested extends AuthEvent {
  final String? code;

  const AuthLoginRequested({this.code});

  @override
  List<Object?> get props => [code];
}

class AuthLogoutRequested extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final InstagramUser user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  final String oauthUrl;

  const AuthUnauthenticated(this.oauthUrl);

  @override
  List<Object?> get props => [oauthUrl];
}

class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc(this._authRepository) : super(AuthInitial()) {
    on<AuthCheckStatus>(_onCheckStatus);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onCheckStatus(
    AuthCheckStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    // Check if user is already logged in
    final isLoggedIn = _authRepository.isLoggedIn();

    if (isLoggedIn) {
      // Try to auto-login
      final success = await _authRepository.autoLogin();
      if (success) {
        final user = _authRepository.getCachedUser();
        if (user != null) {
          emit(AuthAuthenticated(user));
        } else {
          emit(AuthUnauthenticated(_authRepository.getOAuthUrl()));
        }
      } else {
        emit(AuthUnauthenticated(_authRepository.getOAuthUrl()));
      }
    } else {
      emit(AuthUnauthenticated(_authRepository.getOAuthUrl()));
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    if (event.code == null || event.code!.isEmpty) {
      emit(AuthUnauthenticated(_authRepository.getOAuthUrl()));
      return;
    }

    final success = await _authRepository.loginWithCode(event.code!);

    if (success) {
      final user = _authRepository.getCachedUser();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthError('Failed to get user data'));
      }
    } else {
      emit(const AuthError('Login failed. Please try again.'));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    await _authRepository.logout();
    emit(AuthUnauthenticated(_authRepository.getOAuthUrl()));
  }
}
