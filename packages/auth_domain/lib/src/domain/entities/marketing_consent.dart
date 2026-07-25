/// Registration requires an explicit choice — there is deliberately no
/// "undecided"/null state once a `RegistrationProfile` is submitted (spec
/// §10: "Marketing preference must be explicitly selected").
enum MarketingConsent { allow, deny }
