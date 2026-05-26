import 'dart:io';
import 'package:favorite_places_app/utils/uuid_util.dart';

class Place {
  final String id;
  final String title;
  final File image;
  final PlaceLocation location;

  Place({
    String? id,
    required this.title,
    required this.image,
    required this.location,
  }) : id = id ?? UuidUtil.getNewUuid();

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'title': title,
      'image': image.path,
      'lat': location.latitude,
      'lng': location.longitude,
      'address': location.address,
    };
  }

  factory Place.fromMap(Map<String, Object?> map) {
    File image = File(map['image'] as String);

    return Place(
      id: map['id'] as String,
      title: map['title'] as String,
      image: image,
      location: PlaceLocation(
        latitude: map['lat'] as double,
        longitude: map['lng'] as double,
        address: map['address'] as String,
      ),
    );
  }
}

class PlaceLocation {
  final double latitude;
  final double longitude;
  final String address;

  const PlaceLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
}
