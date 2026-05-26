import 'dart:io';

import 'package:favorite_places_app/models/place.dart';
import 'package:favorite_places_app/models/form_type.dart';
import 'package:favorite_places_app/providers/favorite_places_provider.dart';
import 'package:favorite_places_app/widgets/image_input.dart';
import 'package:favorite_places_app/widgets/location_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlaceFormPage extends ConsumerStatefulWidget {
  const PlaceFormPage({super.key, required this.formType, this.place});

  final FormType formType;
  final Place? place;

  @override
  ConsumerState<PlaceFormPage> createState() => _PlaceFormPageState();
}

class _PlaceFormPageState extends ConsumerState<PlaceFormPage> {
  final _formKey = GlobalKey<FormState>();
  late String? _title;
  late File? _image;
  late PlaceLocation? _location;

  @override
  void initState() {
    super.initState();
    if (widget.formType == FormType.editRecord) {
      _title = widget.place!.title;
      _image = widget.place!.image;
      _location = widget.place!.location;
    } else {
      _title = null;
      _image = null;
      _location = null;
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_image == null) {
      return;
    }

    _formKey.currentState!.save();
    final notifier = ref.read(favoritePlacesProvider.notifier);
    if (widget.formType == FormType.newRecord) {
      notifier.addPlace(
        Place(
          title: _title!,
          image: _image!,
          location: _location!,
        ),
      );
    } else {
      notifier.updatePlace(
        widget.place!.id,
        Place(
          id: widget.place!.id,
          title: _title!,
          image: _image!,
          location: _location!,
        ),
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.formType == FormType.newRecord ? 'New Place' : 'Edit Place',
        ),
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              TextFormField(
                initialValue: _title,
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface, // This ensures proper contrast
                ),
                decoration: InputDecoration(labelText: 'Title'),
                onSaved: (value) => _title = value,
              ),
              ImageInput(onSelectImage: (value) => _image = value),
              LocationInput(onSelectLocation: (value) => _location = value),
              FilledButton.icon(
                icon: Icon(
                  Icons.add,
                  color: Theme.of(context).colorScheme.primary,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainer,
                ),
                onPressed: _submitForm,
                label: Text(
                  'Add New Place',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
