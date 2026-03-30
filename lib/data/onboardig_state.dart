class OnboardingState {
  final int? id;
  final String? email;
  final bool emailVerified;
  final String? pinHash;
  final bool pinCreated;
  final String? country;
  final String? currency;
  final String? currencySymbol;
  final String? businessType; // 'product' or 'service'
  final bool onboardingCompleted;

  OnboardingState({
    this.id,
    this.email,
    this.emailVerified = false,
    this.pinHash,
    this.pinCreated = false,
    this.country,
    this.currency,
    this.currencySymbol,
    this.businessType,
    this.onboardingCompleted = false,
  });

  OnboardingState copyWith({
    int? id,
    String? email,
    bool? emailVerified,
    String? pinHash,
    bool? pinCreated,
    String? country,
    String? currency,
    String? currencySymbol,
    String? businessType,
    bool? onboardingCompleted,
  }) {
    return OnboardingState(
      id: id ?? this.id,
      email: email ?? this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      pinHash: pinHash ?? this.pinHash,
      pinCreated: pinCreated ?? this.pinCreated,
      country: country ?? this.country,
      currency: currency ?? this.currency,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      businessType: businessType ?? this.businessType,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'email_verified': emailVerified ? 1 : 0,
      'pin': pinHash,
      'pin_created': pinCreated ? 1 : 0,
      'country': country,
      'currency': currency,
      'currency_symbol': currencySymbol,
      'business_type': businessType,
      'onboarding_completed': onboardingCompleted ? 1 : 0,
    };
  }

  factory OnboardingState.fromMap(Map<String, dynamic> map) {
    return OnboardingState(
      id: map['id'] as int?,
      email: map['email'] as String?,
      emailVerified: (map['email_verified'] ?? 0) == 1,
      pinHash: map['pin'] as String?,
      pinCreated: (map['pin_created'] ?? 0) == 1,
      country: map['country'] as String?,
      currency: map['currency'] as String?,
      currencySymbol: map['currency_symbol'] as String?,
      businessType: map['business_type'] as String?,
      onboardingCompleted: (map['onboarding_completed'] ?? 0) == 1,
    );
  }
}