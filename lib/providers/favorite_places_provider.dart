import 'package:favorite_places_app/models/place.dart';
import 'package:favorite_places_app/providers/database_provider.dart';
import 'package:favorite_places_app/services/places_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart' as syspath;
import 'package:path/path.dart' as path;

final placeServiceProvider = Provider<PlacesService>((ref) {
  final databaseService = ref.read(databaseServiceProvider);
  return PlacesService(databaseService);
});

class FavoritePlacesNotifier extends AsyncNotifier<List<Place>> {
  late PlacesService _service;

  @override
  build() async {
    _service = ref.read(placeServiceProvider);
    return await _service.getAllPlaces();
  }

  Future<List<Place>> _loadPlaces() async {
    try {
      return await _service.getAllPlaces();
    } catch (e) {
      print(e.toString());
      return [];
    }
  }

  void fetchPlaces() async {
    state = AsyncValue.loading();
    try {
      final places = await _loadPlaces();
      state = AsyncValue.data(places);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void addPlace(Place place) async {
    state = AsyncValue.loading();

    try {
      final appDir = await syspath.getApplicationDocumentsDirectory();
      final filename = path.basename(place.image.path);
      final copiedImage = await place.image.copy('${appDir.path}/$filename');

      Place newPlace = Place(
        id: place.id,
        title: place.title,
        image: copiedImage,
        location: place.location,
      );

      await _service.addPlace(newPlace);
      final currentItems = state.value ?? [];

      state = AsyncValue.data([...currentItems, newPlace]);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  void updatePlace(String id, Place place) {
    // state = state.map((p) => p.id == id ? place : p).toList();
  }

  void removePlace(String id) async {
    state = AsyncValue.loading();

    try {
      final result = await _service.deletePlace(id);

      if (!result) throw Exception('Unable to delete place');
      final currentItems = state.value ?? [];

      state = AsyncValue.data([
        ...currentItems.where((place) => place.id != id),
      ]);
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final favoritePlacesProvider =
    AsyncNotifierProvider.autoDispose<FavoritePlacesNotifier, List<Place>>(
      () => FavoritePlacesNotifier(),
    );
