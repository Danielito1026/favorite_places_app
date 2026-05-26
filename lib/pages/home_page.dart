import 'package:favorite_places_app/pages/place_details_page.dart';
import 'package:favorite_places_app/providers/favorite_places_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(favoritePlacesProvider);

    return placesAsync.when(
      data: (places) {
        if (places.isEmpty) {
          return Center(
            child: Text(
              'No places added yet',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 16),
          itemCount: places.length,
          itemBuilder: (ctx, index) => Dismissible(
            key: ValueKey(places[index].id),
            onDismissed: (direction) {
              ref
                  .read(favoritePlacesProvider.notifier)
                  .removePlace(places[index].id);
            },
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => PlaceDetailsPage(place: places[index]),
                  ),
                );
              },
              leading: CircleAvatar(
                radius: 26,
                backgroundImage: FileImage(places[index].image),
              ),
              title: Text(
                places[index].title,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              subtitle: Text(
                places[index].location.address,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        );
      },
      error: (err, stackTrace) => Center(
        child: Row(
          children: [
            Icon(Icons.error, size: 32, color: Theme.of(context).colorScheme.error),
            Text(
              err.toString(),
              softWrap: true,
              overflow: TextOverflow.clip,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ],
        ),
      ),
      loading: () => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 16,
          children: [
            CircularProgressIndicator.adaptive(),
            Text(
              'Loading your grocery items...',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
