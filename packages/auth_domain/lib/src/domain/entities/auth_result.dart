import 'package:equatable/equatable.dart';

import 'auth_session.dart';

final class AuthResult extends Equatable {
  const AuthResult({required this.session});

  final AuthSession session;

  @override
  List<Object?> get props => [session];
}
