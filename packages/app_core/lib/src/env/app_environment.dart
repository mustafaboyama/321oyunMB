enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromName(String value) =>
      AppEnvironment.values.firstWhere(
        (e) => e.name == value,
        orElse: () => AppEnvironment.development,
      );
}
