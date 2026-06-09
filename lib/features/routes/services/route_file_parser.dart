import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:latlong2/latlong.dart';
import 'package:xml/xml.dart';

import '../../../core/utils/geo_utils.dart';

class ParsedRouteFile {
  const ParsedRouteFile({
    required this.fileName,
    required this.format,
    required this.points,
    required this.distanceKm,
  });

  final String fileName;
  final String format;
  final List<LatLng> points;
  final double distanceKm;
}

class RouteFileParser {
  const RouteFileParser();

  ParsedRouteFile parse({required String fileName, required Uint8List bytes}) {
    final extension = _extensionFor(fileName);
    final points = switch (extension) {
      'gpx' => _parseGpx(utf8.decode(bytes, allowMalformed: true)),
      'kml' => _parseKml(utf8.decode(bytes, allowMalformed: true)),
      'kmz' => _parseKmz(bytes),
      _ => throw StateError('Unsupported route file type: .$extension'),
    };

    final cleaned = _dedupe(points);
    if (cleaned.length < 2) {
      throw StateError('No route line found in $fileName');
    }

    return ParsedRouteFile(
      fileName: fileName,
      format: extension.toUpperCase(),
      points: cleaned,
      distanceKm: polylineDistanceKm(cleaned),
    );
  }

  List<LatLng> _parseGpx(String xml) {
    final document = XmlDocument.parse(xml);
    final points = <LatLng>[];

    for (final element in document.descendants.whereType<XmlElement>()) {
      final name = element.name.local;
      if (name != 'trkpt' && name != 'rtept') continue;

      final latitude = double.tryParse(element.getAttribute('lat') ?? '');
      final longitude = double.tryParse(element.getAttribute('lon') ?? '');
      if (latitude == null || longitude == null) continue;

      points.add(LatLng(latitude, longitude));
    }

    if (points.isNotEmpty) return points;

    for (final element in document.descendants.whereType<XmlElement>()) {
      if (element.name.local != 'wpt') continue;
      final latitude = double.tryParse(element.getAttribute('lat') ?? '');
      final longitude = double.tryParse(element.getAttribute('lon') ?? '');
      if (latitude == null || longitude == null) continue;
      points.add(LatLng(latitude, longitude));
    }

    return points;
  }

  List<LatLng> _parseKml(String xml) {
    final document = XmlDocument.parse(xml);
    final points = <LatLng>[];

    for (final element in document.descendants.whereType<XmlElement>()) {
      if (element.name.local != 'coordinates') continue;
      points.addAll(_parseKmlCoordinates(element.innerText));
    }

    for (final element in document.descendants.whereType<XmlElement>()) {
      if (element.name.local != 'coord') continue;
      final values = element.innerText.trim().split(RegExp(r'\s+'));
      if (values.length < 2) continue;
      final longitude = double.tryParse(values[0]);
      final latitude = double.tryParse(values[1]);
      if (latitude == null || longitude == null) continue;
      points.add(LatLng(latitude, longitude));
    }

    return points;
  }

  List<LatLng> _parseKmz(Uint8List bytes) {
    final archive = ZipDecoder().decodeBytes(bytes);
    final kmlFiles = archive.files.where(
      (file) => file.isFile && file.name.toLowerCase().endsWith('.kml'),
    );

    final kmlFile = kmlFiles.cast<ArchiveFile?>().firstWhere(
      (file) => file?.name.toLowerCase().endsWith('doc.kml') ?? false,
      orElse: () => kmlFiles.isEmpty ? null : kmlFiles.first,
    );

    if (kmlFile == null) {
      throw StateError('KMZ file does not contain a KML route.');
    }

    return _parseKml(utf8.decode(kmlFile.content, allowMalformed: true));
  }

  List<LatLng> _parseKmlCoordinates(String raw) {
    final points = <LatLng>[];
    for (final coordinate in raw.trim().split(RegExp(r'\s+'))) {
      final values = coordinate.split(',');
      if (values.length < 2) continue;
      final longitude = double.tryParse(values[0]);
      final latitude = double.tryParse(values[1]);
      if (latitude == null || longitude == null) continue;
      points.add(LatLng(latitude, longitude));
    }
    return points;
  }

  List<LatLng> _dedupe(List<LatLng> points) {
    final cleaned = <LatLng>[];
    for (final point in points) {
      if (cleaned.isEmpty || haversineDistanceKm(cleaned.last, point) > 0.005) {
        cleaned.add(point);
      }
    }
    return cleaned;
  }

  String _extensionFor(String fileName) {
    final normalized = fileName.toLowerCase();
    final dot = normalized.lastIndexOf('.');
    return dot == -1 ? normalized : normalized.substring(dot + 1);
  }
}
