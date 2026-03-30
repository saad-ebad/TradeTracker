class EmailModel {
  final String email;
  EmailModel(this.email);
}

class OtpModel {
  final String code;
  OtpModel(this.code);
}

class BusinessSetupModel {
  final String shopName;
  final String businessType; // 'shop', 'service', 'both'
  final String currency;
  final String? address;
  final DateTime startDate;
  final bool taxEnabled;

  BusinessSetupModel({
    required this.shopName,
    required this.businessType,
    required this.currency,
    this.address,
    required this.startDate,
    required this.taxEnabled,
  });
}

class PinModel {
  final String pin;
  PinModel(this.pin);
}