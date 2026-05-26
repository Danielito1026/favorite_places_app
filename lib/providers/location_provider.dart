import 'dart:async';
import 'package:favorite_places_app/models/place.dart';
import 'package:favorite_places_app/services/location_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:location/location.dart';

final locationServiceProvider = Provider<LocationService>((ref) {
  return LocationService();
});

final locationNotifierProvider =
    AsyncNotifierProvider.autoDispose<LocationNotifier, PlaceLocation?>(
      () => LocationNotifier(),
    );

class LocationNotifier extends AsyncNotifier<PlaceLocation?> {
  final Location _location = Location();
  late LocationService _service;
  late bool _serviceEnabled;
  late PermissionStatus _permissionGranted;
  @override
  FutureOr<PlaceLocation?> build() async {
    _service = ref.read(locationServiceProvider);

    _serviceEnabled = await _location.serviceEnabled();
    if (!_serviceEnabled) {
      _serviceEnabled = await _location.requestService();
      if (!_serviceEnabled) {
        return null;
      }
    }

    _permissionGranted = await _location.hasPermission();
    if (_permissionGranted == PermissionStatus.denied) {
      _permissionGranted = await _location.requestPermission();
      if (_permissionGranted != PermissionStatus.granted) {
        return null;
      }
    }

    return null;
  }

  Future<void> fetchCurrentLocation() async {
    state = AsyncValue.loading();
    try {
      LocationData locationData;
      locationData = await _location.getLocation();
      final lat = locationData.latitude!;
      final lng = locationData.longitude!;

      if (locationData.latitude == null || locationData.longitude == null) {
        throw Exception('Error fetching location');
      }

      final address = await _service.getFormattedAddress(lat, lng);
      state = AsyncValue.data(
        PlaceLocation(latitude: lat, longitude: lng, address: address),
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> setLocation(
    double latitude,
    double longitude,
    String address,
  ) async {
    state = AsyncValue.loading();

    try {
      final address = await _service.getFormattedAddress(latitude, longitude);
      state = AsyncValue.data(
        PlaceLocation(
          latitude: latitude,
          longitude: longitude,
          address: address,
        ),
      );
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> removeLocation() async {
    state = AsyncData(null);
  }
}
