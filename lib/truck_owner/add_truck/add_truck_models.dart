import 'dart:typed_data';

import 'package:truetruck/services/truck_api.dart';

class TruckListingData {
  TruckListingData();

  int? truckId;
  int published = 0;

  // Step 1: Truck Details
  String truckName = '';
  String? truckType;
  String loadCapacity = '';
  String loadUnit = 'Ton';
  String? bodyType;
  String registrationNumber = '';
  String? serviceLocation;
  String description = '';

  // Step 2: Vehicle Photos & Documents
  final List<String> photoPaths = [];
  String? remotePhotoUrl;
  String? rcDocPath;
  Uint8List? rcDocBytes;
  String? rcDocName;
  String? remoteRcDocUrl;
  String? permitDocPath;
  Uint8List? permitDocBytes;
  String? permitDocName;
  String? remotePermitDocUrl;

  // Step 3: Additional Information
  bool availableNow = true;
  DateTime? availableFromDate;
  String? tripType;
  final Set<String> preferredLoadTypes = {'General'};
  String routePreference = '';
  String otherDetails = '';

  void applyServerTruck(TruckItem item) {
    if (item.id > 0) truckId = item.id;
    published = item.published;
    if (item.truckName.isNotEmpty) truckName = item.truckName;
    if (item.truckType.isNotEmpty) truckType = item.truckType;
    if (item.loadCapacity.isNotEmpty) loadCapacity = item.loadCapacity;
    if (item.loadUnit.isNotEmpty) loadUnit = item.loadUnit;
    if (item.bodyType.isNotEmpty) bodyType = item.bodyType;
    if (item.registrationNumber.isNotEmpty) {
      registrationNumber = item.registrationNumber;
    }
    if (item.routes.isNotEmpty) serviceLocation = item.routes;
    if (item.description.isNotEmpty) description = item.description;
    if (item.photos.isNotEmpty) remotePhotoUrl = item.photos;
    if (item.rcDoc.isNotEmpty) remoteRcDocUrl = item.rcDoc;
    if (item.permitDoc.isNotEmpty) remotePermitDocUrl = item.permitDoc;
    if (item.availability.isNotEmpty) {
      availableNow = item.availability.toLowerCase() == 'now';
    }
    if (item.availDate.isNotEmpty) {
      availableFromDate = DateTime.tryParse(item.availDate);
    }
    if (item.tripType.isNotEmpty) tripType = item.tripType;
    if (item.loadType.isNotEmpty) {
      final Set<String> parsed = item.loadType
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet();
      if (parsed.isNotEmpty) {
        preferredLoadTypes
          ..clear()
          ..addAll(parsed);
      }
    }
    if (item.routePreference.isNotEmpty) {
      routePreference = item.routePreference;
    }
    if (item.otherDetails.isNotEmpty) otherDetails = item.otherDetails;
  }

  factory TruckListingData.fromTruckItem(TruckItem item) {
    final TruckListingData data = TruckListingData();
    data.applyServerTruck(item);
    return data;
  }
}
