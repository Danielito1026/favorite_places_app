import 'package:favorite_places_app/models/place.dart';
import 'package:favorite_places_app/pages/map_page.dart';
import 'package:favorite_places_app/providers/location_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';

class LocationInput extends ConsumerStatefulWidget {
  const LocationInput({super.key, required this.onSelectLocation});
  final void Function(PlaceLocation location) onSelectLocation;

  @override
  ConsumerState<LocationInput> createState() => _LocationInputState();
}

class _LocationInputState extends ConsumerState<LocationInput> {
  bool _isLoading = false;
  Future<void> _getCurrentLocation() async {
    ref.read(locationNotifierProvider.notifier).fetchCurrentLocation();
  }

  void _selectOnMap() async {
    setState(() {
      _isLoading = true;
    });
    try {
      Location location = Location();
      LocationData locationData;
      locationData = await location.getLocation();
      final lat = locationData.latitude!;
      final lng = locationData.longitude!;

      if (!mounted) return;

      final selectedLocation = await Navigator.push<LatLng>(
        context,
        MaterialPageRoute(
          builder: (ctx) => MapPage(
            location: PlaceLocation(latitude: lat, longitude: lng, address: ''),
            isSelecting: true,
          ),
        ),
      );

      if (selectedLocation == null) {
        return;
      }

      String address = await ref
          .read(locationServiceProvider)
          .getFormattedAddress(
            selectedLocation.latitude,
            selectedLocation.longitude,
          );

      await ref
          .read(locationNotifierProvider.notifier)
          .setLocation(
            selectedLocation.latitude,
            selectedLocation.longitude,
            address,
          );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String get locationImage {
    final locationAsync = ref.read(locationNotifierProvider);
    if (locationAsync.value == null) {
      return '';
    }

    final apiKey = dotenv.get('GOOGLE_MAP_API_KEY');

    final lat = locationAsync.value!.latitude;
    final lng = locationAsync.value!.longitude;

    return 'https://maps.googleapis.com/maps/api/staticmap?center=$lat,$lng&zoom=16&size=600x300&maptype=roadmap&markers=color:red%7Clabel:A%7C$lat,$lng&key=$apiKey';
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationNotifierProvider);

    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          clipBehavior: Clip.hardEdge,
          alignment: AlignmentGeometry.center,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.2),
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: locationAsync.when(
            data: (location) {
              if (locationImage.isEmpty) {
                return Text(
                  'No location chosen yet',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                );
              } else {
                widget.onSelectLocation(location!);
                return Stack(
                  children: [
                    Image.network(
                      locationImage,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: Colors.white,
                          ),
                          onPressed: ref.read(locationNotifierProvider.notifier).removeLocation,
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
            error: (error, stackTrace) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 12,
              children: [
                Icon(Icons.error, color: Theme.of(context).colorScheme.error),
                Text(
                  'Error fetching location',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
            loading: () => Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 16,
              children: [
                CircularProgressIndicator.adaptive(),
                Text(
                  'Loading your location...',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _getCurrentLocation,
              icon: Icon(Icons.location_on),
              label: Text('Get Current Location'),
            ),
            TextButton.icon(
              onPressed: _selectOnMap,
              icon: _isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(),
                    )
                  : const Icon(Icons.map),
              label: _isLoading
                  ? const Text('Loading map...')
                  : Text('Select on Map'),
            ),
          ],
        ),
      ],
    );
  }
}
