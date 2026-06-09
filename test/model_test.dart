import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:archive/archive.dart';
import 'package:latlong2/latlong.dart';
import 'package:road_lore/core/utils/slugify.dart';
import 'package:road_lore/core/utils/geo_utils.dart';
import 'package:road_lore/features/routes/services/route_file_parser.dart';
import 'package:road_lore/models/place_model.dart';
import 'package:road_lore/models/road_route_model.dart';

void main() {
  test('slugify creates stable slugs', () {
    expect(
      slugify('Manali to Tirthan Scenic Detour'),
      'manali-to-tirthan-scenic-detour',
    );
    expect(slugify('  Hidden   Food Stop!  '), 'hidden-food-stop');
  });

  test('PlaceModel parses Supabase rows', () {
    final place = PlaceModel.fromJson({
      'id': 'place-1',
      'title': 'Riverside Bend',
      'slug': 'riverside-bend',
      'description': 'Quiet scenic stop',
      'latitude': 32.25,
      'longitude': 77.18,
      'tags': ['river', 'view'],
      'is_featured': true,
    });

    expect(place.title, 'Riverside Bend');
    expect(place.tags, contains('river'));
    expect(place.isFeatured, isTrue);
  });

  test('RoadRouteModel formats estimated time', () {
    final route = RoadRouteModel.fromJson({
      'id': 'route-1',
      'title': 'Valley Route',
      'slug': 'valley-route',
      'summary': 'Scenic drive',
      'description': 'A slower road',
      'estimated_minutes': 145,
    });

    expect(route.estimatedTimeLabel, '2h 25m');
  });

  test('RouteFileParser parses GPX track points', () {
    const gpx = '''
<gpx version="1.1">
  <trk><trkseg>
    <trkpt lat="32.2432" lon="77.1892" />
    <trkpt lat="32.1097" lon="77.1635" />
  </trkseg></trk>
</gpx>
''';

    final parsed = const RouteFileParser().parse(
      fileName: 'route.gpx',
      bytes: Uint8List.fromList(utf8.encode(gpx)),
    );

    expect(parsed.points, hasLength(2));
    expect(parsed.distanceKm, greaterThan(0));
  });

  test('RouteFileParser parses KML coordinates', () {
    const kml = '''
<kml><Document><Placemark><LineString><coordinates>
77.1892,32.2432,0 77.1635,32.1097,0
</coordinates></LineString></Placemark></Document></kml>
''';

    final parsed = const RouteFileParser().parse(
      fileName: 'route.kml',
      bytes: Uint8List.fromList(utf8.encode(kml)),
    );

    expect(parsed.points.first.latitude, 32.2432);
    expect(parsed.points.last.longitude, 77.1635);
  });

  test('RouteFileParser parses KMZ archives', () {
    const kml = '''
<kml><Document><Placemark><LineString><coordinates>
77.1892,32.2432,0 77.1635,32.1097,0
</coordinates></LineString></Placemark></Document></kml>
''';
    final archive = Archive()..addFile(ArchiveFile.string('doc.kml', kml));
    final bytes = ZipEncoder().encodeBytes(archive);

    final parsed = const RouteFileParser().parse(
      fileName: 'route.kmz',
      bytes: bytes,
    );

    expect(parsed.format, 'KMZ');
    expect(parsed.points, hasLength(2));
  });

  test('placesAlongPolyline finds nearby curated places', () {
    final places = [
      PlaceModel.fromJson({
        'id': 'near',
        'title': 'Near place',
        'slug': 'near-place',
        'description': 'Close to route',
        'latitude': 32.20,
        'longitude': 77.18,
      }),
      PlaceModel.fromJson({
        'id': 'far',
        'title': 'Far place',
        'slug': 'far-place',
        'description': 'Far from route',
        'latitude': 30.00,
        'longitude': 70.00,
      }),
    ];

    final matches = placesAlongPolyline(
      places: places,
      polyline: const [LatLng(32.2432, 77.1892), LatLng(32.1097, 77.1635)],
      thresholdKm: 8,
    );

    expect(matches.map((match) => match.place.id), contains('near'));
    expect(matches.map((match) => match.place.id), isNot(contains('far')));
  });
}
