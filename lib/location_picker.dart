
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class SelectedJobLocation {
  final String district;
  final String khoroo;
  final LatLng coordinates;

  SelectedJobLocation({
    required this.district,
    required this.khoroo,
    required this.coordinates,
  });
}

class LocationPicker extends StatefulWidget {
  final LatLng? initialLocation;

  const LocationPicker({
    super.key,
    this.initialLocation,
  });

  @override
  State<LocationPicker> createState() =>
      _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  late LatLng selectedLocation;

  final MapController mapController = MapController();

  String? selectedDistrict;
  String? selectedKhoroo;

  final Map<String, int> districts = {
    'Баянзүрх дүүрэг': 43,
    'Баянгол дүүрэг': 34,
    'Сүхбаатар дүүрэг': 20,
    'Чингэлтэй дүүрэг': 24,
    'Хан-Уул дүүрэг': 25,
    'Сонгинохайрхан дүүрэг': 43,
    'Налайх дүүрэг': 8,
    'Багануур дүүрэг': 5,
    'Багахангай дүүрэг': 2,
  };

  @override
  void initState() {
    super.initState();

    selectedLocation = widget.initialLocation ??
        const LatLng(47.9184, 106.9177);
  }

  void confirmLocation() {
    if (selectedDistrict == null ||
        selectedKhoroo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Дүүрэг болон хороогоо сонгоно уу.'),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      SelectedJobLocation(
        district: selectedDistrict!,
        khoroo: selectedKhoroo!,
        coordinates: selectedLocation,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int khorooCount =
        selectedDistrict == null
            ? 0
            : districts[selectedDistrict]!;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ажлын байршил сонгох'),
        backgroundColor: const Color(0xFF1769FF),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedDistrict,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Дүүрэг сонгох',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                  items: districts.keys.map((district) {
                    return DropdownMenuItem<String>(
                      value: district,
                      child: Text(district),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedDistrict = value;
                      selectedKhoroo = null;
                    });
                  },
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: selectedKhoroo,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Хороо сонгох',
                    prefixIcon: Icon(Icons.home_work),
                    border: OutlineInputBorder(),
                  ),
                  items: List.generate(
                    khorooCount,
                    (index) {
                      final number = index + 1;
                      return DropdownMenuItem<String>(
                        value: '$number-р хороо',
                        child: Text('$number-р хороо'),
                      );
                    },
                  ),
                  onChanged: selectedDistrict == null
                      ? null
                      : (value) {
                          setState(() {
                            selectedKhoroo = value;
                          });
                        },
                ),
              ],
            ),
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Газрын зураг дээр нарийн байршлаа сонгоно уу.',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: selectedLocation,
                    initialZoom: 13,
                    onTap: (tapPosition, point) {
                      setState(() {
                        selectedLocation = point;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.jobhub.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: selectedLocation,
                          width: 50,
                          height: 50,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 48,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        selectedDistrict == null
                            ? 'Эхлээд дүүргээ сонгоно уу.'
                            : '$selectedDistrict'
                                '${selectedKhoroo == null ? "" : ", $selectedKhoroo"}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(15),
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: confirmLocation,
                icon: const Icon(Icons.check_circle),
                label: const Text(
                  'Энэ байршлыг сонгох',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1769FF),
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
