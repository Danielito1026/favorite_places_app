import 'package:favorite_places_app/models/place.dart';
import 'package:favorite_places_app/services/database_service.dart';

class PlacesService {
  final DatabaseService _databaseService;
  static const String _tableName = 'user_places';

  PlacesService(this._databaseService);

  Future<List<Place>> getAllPlaces() async {
    final places = await _databaseService.query(_tableName);

    return places.map((place) => Place.fromMap(place)).toList();
  }

  Future<Place> addPlace(Place place) async {
    await _databaseService.insert(_tableName, place.toMap());
    return place;
  }

  Future<bool> updatePlace(Place place) async {
    final result = await _databaseService.update(
      _tableName,
      place.toMap(),
      where: 'id = ?',
      whereArgs: [place.id],
    );
    return result > 0;
  }

  Future<bool> deletePlace(String id) async {
    final result = await _databaseService.delete(
      _tableName,
      where: 'id = ?',  // Fixed!
      whereArgs: [id],
    );
    return result > 0;
  }
}
