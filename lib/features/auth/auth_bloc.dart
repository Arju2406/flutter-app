import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/config/app_config.dart';
import '../../core/models/models.dart';
import '../../core/network/api_client.dart';
import '../../core/repositories/platform_repository.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, submitting }

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final String baseUrl;
  final String? error;

  const AuthState({
    required this.status,
    required this.baseUrl,
    this.user,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? baseUrl,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      baseUrl: baseUrl ?? this.baseUrl,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [status, user, baseUrl, error];
}

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {}

class AuthLoginSubmitted extends AuthEvent {
  final String email;
  final String password;
  final String baseUrl;
  const AuthLoginSubmitted({required this.email, required this.password, required this.baseUrl});
  @override
  List<Object?> get props => [email, baseUrl];
}

class AuthLogoutRequested extends AuthEvent {}

class AuthProfileUpdateRequested extends AuthEvent {
  final Map<String, dynamic> patch;
  const AuthProfileUpdateRequested(this.patch);
  @override
  List<Object?> get props => [patch];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this.repository)
      : super(AuthState(status: AuthStatus.unknown, baseUrl: AppConfig.defaultApiBaseUrl)) {
    on<AuthStarted>(_onStarted);
    on<AuthLoginSubmitted>(_onLogin);
    on<AuthLogoutRequested>(_onLogout);
    on<AuthProfileUpdateRequested>(_onProfileUpdate);
  }

  final PlatformRepository repository;

  static const _kBaseUrl = 'tl_base_url';
  static const _kToken = 'tl_token';
  static const _kUser = 'tl_user';

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    var baseUrl = prefs.getString(_kBaseUrl) ?? AppConfig.defaultApiBaseUrl;
    final token = prefs.getString(_kToken);
    final managedTunnel = baseUrl.contains('.trycloudflare.com') || !prefs.containsKey(_kBaseUrl);

    // Quick-tunnel URLs change when cloudflared restarts. The public
    // discovery file keeps installs working without a rebuild.
    if (managedTunnel) {
      final discovered = await repository.discoverBaseUrl();
      if (discovered != null && discovered != baseUrl) {
        baseUrl = discovered;
        await prefs.setString(_kBaseUrl, baseUrl);
      }
    }

    repository.setBaseUrl(baseUrl);
    repository.api.setToken(token);
    if (token == null || token.isEmpty) {
      emit(AuthState(status: AuthStatus.unauthenticated, baseUrl: baseUrl));
      return;
    }
    try {
      final user = await repository.me();
      emit(AuthState(status: AuthStatus.authenticated, baseUrl: baseUrl, user: user));
    } catch (_) {
      // The saved tunnel may have rotated: refresh discovery once and retry.
      if (managedTunnel) {
        final retryUrl = await repository.discoverBaseUrl();
        if (retryUrl != null && retryUrl != baseUrl) {
          baseUrl = retryUrl;
          repository.setBaseUrl(baseUrl);
          await prefs.setString(_kBaseUrl, baseUrl);
          try {
            final user = await repository.me();
            emit(AuthState(status: AuthStatus.authenticated, baseUrl: baseUrl, user: user));
            return;
          } catch (_) {
            // Fall through and require a fresh sign-in.
          }
        }
      }
      repository.api.setToken(null);
      await prefs.remove(_kToken);
      emit(AuthState(status: AuthStatus.unauthenticated, baseUrl: baseUrl));
    }
  }

  Future<void> _onLogin(AuthLoginSubmitted event, Emitter<AuthState> emit) async {
    final baseUrl = normalizeBaseUrl(event.baseUrl);
    if (baseUrl.isEmpty) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, error: 'Enter the API base URL'));
      return;
    }
    emit(state.copyWith(status: AuthStatus.submitting, baseUrl: baseUrl, clearError: true));
    try {
      repository.setBaseUrl(baseUrl);
      final data = await repository.login(event.email, event.password);
      final user = UserModel.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      final token = data['token']?.toString() ?? '';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kBaseUrl, baseUrl);
      await prefs.setString(_kToken, token);
      await prefs.setString(_kUser, jsonEncode(user.raw));
      emit(AuthState(status: AuthStatus.authenticated, baseUrl: baseUrl, user: user));
    } on ApiException catch (e) {
      emit(AuthState(status: AuthStatus.unauthenticated, baseUrl: baseUrl, error: e.message));
    } catch (_) {
      emit(AuthState(status: AuthStatus.unauthenticated, baseUrl: baseUrl, error: 'Could not sign in. Please try again.'));
    }
  }

  Future<void> _onLogout(AuthLogoutRequested event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kToken);
    await prefs.remove(_kUser);
    repository.api.setToken(null);
    emit(AuthState(status: AuthStatus.unauthenticated, baseUrl: repository.baseUrl));
  }

  Future<void> _onProfileUpdate(AuthProfileUpdateRequested event, Emitter<AuthState> emit) async {
    try {
      final updated = await repository.updateMe(event.patch);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kUser, jsonEncode(updated.raw));
      emit(state.copyWith(user: updated, clearError: true));
    } on ApiException catch (e) {
      emit(state.copyWith(error: e.message));
    } catch (_) {
      emit(state.copyWith(error: 'Profile update failed'));
    }
  }
}
