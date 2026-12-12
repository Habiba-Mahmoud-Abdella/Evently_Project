import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently/core/services/firebase_firestore_serivce.dart';
import 'package:evently/core/theme/color_palette.dart';
import 'package:evently/models/event_data_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';

class MapView extends StatefulWidget {
  const MapView({super.key});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  static const LatLng _defaultLocation = LatLng(30.0444, 31.2357); // Cairo default

  void _showEventDetails(BuildContext context, EventDataModel event) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.eventTitle,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: ColorPalette.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Chip(
                    label: Text(
                      event.eventCategory,
                      style: const TextStyle(color: ColorPalette.white),
                    ),
                    backgroundColor: ColorPalette.primaryColor,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    DateFormat("dd MMM yyyy - hh:mm a").format(event.eventDate),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
              if (event.eventDescription.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  event.eventDescription,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              if (event.eventLocation.isNotEmpty) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on, color: ColorPalette.primaryColor),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        event.eventLocation,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<EventDataModel>>(
      stream: FirebaseFirestoreService.getAllUserEventsStream(),
      builder: (context, snapshot) {
        final List<EventDataModel> events = snapshot.hasData
            ? snapshot.data!.docs
                .map((doc) => doc.data())
                .where((e) => e.latitude != null && e.longitude != null)
                .toList()
            : [];

        LatLng initialCenter = _defaultLocation;
        if (events.isNotEmpty &&
            events.first.latitude != null &&
            events.first.longitude != null) {
          initialCenter = LatLng(events.first.latitude!, events.first.longitude!);
        }

        return FlutterMap(
          options: MapOptions(
            initialCenter: initialCenter,
            initialZoom: 12.0,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.evently',
            ),
            MarkerLayer(
              markers: events.map((event) {
                return Marker(
                  point: LatLng(event.latitude!, event.longitude!),
                  width: 45,
                  height: 45,
                  child: GestureDetector(
                    onTap: () => _showEventDetails(context, event),
                    child: const Icon(
                      Icons.location_on,
                      color: ColorPalette.primaryColor,
                      size: 45,
                    ),
                  ),
                );
              }).toList(),
            ),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  'OpenStreetMap contributors',
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
