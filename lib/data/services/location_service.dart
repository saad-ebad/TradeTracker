import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import '../onboarding_repository.dart';

class LocationService {
  final OnboardingRepository _repo;

  LocationService(this._repo);

  Future<void> captureCountryAndCurrency() async {
    // 1. Request permission
    final permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      // handle gracefully, maybe default currency, or keep null
      return;
    }

    // 2. Get current position
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );

    // 3. Reverse geocode
    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    final country = placemarks.isNotEmpty ? placemarks.first.country : null;

    if (country == null) {
      return;
    }

    final info = _mapCountryToCurrency(country);

    await _repo.setLocationAndCurrency(
      country: country,
      currency: info.currency,
      currencySymbol: info.currencySymbol,
    );
  }

  _CurrencyInfo _mapCountryToCurrency(String country) {
    switch (country.toLowerCase()) {
      case 'pakistan':
        return _CurrencyInfo(currency: 'PKR', currencySymbol: '₨');
      case 'united states':
      case 'united states of america':
      case 'usa':
        return _CurrencyInfo(currency: 'USD', currencySymbol: '\$');
      case 'united kingdom':
      case 'uk':
        return _CurrencyInfo(currency: 'GBP', currencySymbol: '£');
      case 'germany':
      case 'france':
      case 'italy':
      case 'spain':
      case 'netherlands':
      case 'belgium':
      case 'portugal':
      case 'austria':
      case 'finland':
      case 'ireland':
      case 'luxembourg':
      case 'greece':
      case 'cyprus':
      case 'estonia':
      case 'latvia':
      case 'lithuania':
      case 'malta':
      case 'slovakia':
      case 'slovenia':
      // EU – using EUR
        return _CurrencyInfo(currency: 'EUR', currencySymbol: '€');
      default:
      // fallback (you can customize)
        return _CurrencyInfo(currency: 'USD', currencySymbol: '\$');
    }
  }
}

class _CurrencyInfo {
  final String currency;
  final String currencySymbol;
  _CurrencyInfo({required this.currency, required this.currencySymbol});
}