import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';

import 'auth_event.dart';
import 'auth_state.dart';



class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  StreamSubscription<UserEntity?>? _userSub;

  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthUserChanged>(_onUserChanged);   // constructor mein
  }

  Future<void> _onCheckRequested(
      AuthCheckRequested event,
      Emitter<AuthState> emit,
      ) async {
    _userSub?.cancel();
    _userSub = _repository.authStateChanges.listen(
          (user) => add(AuthUserChanged(user)),   // _onCheckRequested mein

    );
  }

  void _onUserChanged(AuthUserChanged event, Emitter<AuthState> emit) {
    if (event.user != null) {
      emit(AuthState(status: AuthStatus.authenticated, user: event.user));
    } else {
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onGoogleSignIn(
      AuthGoogleSignInRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final user = await _repository.signInWithGoogle();
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on AuthFailure catch (f) {
      emit(AuthState(status: AuthStatus.failure, errorMessage: f.message));
      emit(const AuthState(status: AuthStatus.unauthenticated));
    }
  }

  Future<void> _onSignOut(
      AuthSignOutRequested event,
      Emitter<AuthState> emit,
      ) async {
    await _repository.signOut();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  @override
  Future<void> close() {
    _userSub?.cancel();
    return super.close();
  }
}