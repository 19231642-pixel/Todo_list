class AuthState {
  final bool isLoggedIn;
  const AuthState({required this.isLoggedIn});

  AuthState copyWith({bool? isLoggedIn}) =>
      AuthState(isLoggedIn: isLoggedIn ?? this.isLoggedIn);
}
