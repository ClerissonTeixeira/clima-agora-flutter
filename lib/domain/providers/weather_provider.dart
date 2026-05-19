import 'package:flutter_application/data/models/weather_model.dart';
import 'package:flutter_application/data/repositories/weather_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

final weatherRepositoryProvider = Provider((ref) => WeatherRepository());

final selectedLocationProvider = StateProvider<Map<String, double>?>(
  (ref) => null,
);

final selectedCityNameProvider = StateProvider<String?>((ref) => null);

final weatherProvider = FutureProvider<WeatherModel>((ref) async {
  final selectedLocation = ref.watch(selectedLocationProvider);
  final repo = ref.read(weatherRepositoryProvider);

  if (selectedLocation != null) {
    return repo.fetchWeather(
      lat: selectedLocation['lat']!,
      lon: selectedLocation['lon']!,
    );
  }

  final permission = await Geolocator.requestPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    ref.read(selectedCityNameProvider.notifier).state = 'Sao Paulo';
    return repo.fetchWeather(lat: -23.5505, lon: -46.6333);
  }

  final position = await Geolocator.getCurrentPosition();
  return repo.fetchWeather(lat: position.latitude, lon: position.longitude);
});
