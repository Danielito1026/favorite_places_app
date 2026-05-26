import 'package:favorite_places_app/models/form_type.dart';
import 'package:favorite_places_app/pages/home_page.dart';
import 'package:favorite_places_app/pages/place_form_page.dart';
import 'package:flutter/material.dart';

class WidgetTree extends StatefulWidget {
  const WidgetTree({super.key});

  @override
  State<WidgetTree> createState() => _WidgetTreeState();
}

class _WidgetTreeState extends State<WidgetTree> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Your Places'),backgroundColor: Theme.of(context).colorScheme.surfaceContainer,),
      body: HomePage(),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlaceFormPage(formType: FormType.newRecord),
            ),
          );
        },
        label: Text('Add Place'),
        icon: Icon(Icons.add),
      ),
    );
  }
}
