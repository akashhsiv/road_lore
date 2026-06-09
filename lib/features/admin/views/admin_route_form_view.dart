import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/providers/supabase_provider.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../core/utils/slugify.dart';
import '../../../core/utils/validators.dart';
import '../../../models/road_route_model.dart';
import '../../../models/route_point_model.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../routes/providers/route_providers.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_gate.dart';
import '../widgets/map_coordinate_picker.dart';

class AdminRouteFormView extends ConsumerWidget {
  const AdminRouteFormView({this.routeId, super.key});

  final String? routeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (routeId == null || routeId == 'new') {
      return const AdminGate(child: _RouteFormScaffold());
    }

    final routeAsync = ref.watch(routeDetailProvider(routeId!));
    final pointsAsync = ref.watch(routePointsProvider(routeId!));
    final placesAsync = ref.watch(routePlacesProvider(routeId!));

    return AdminGate(
      child: AsyncValueView(
        value: routeAsync,
        isEmpty: (route) => route == null,
        data: (route) {
          final points = pointsAsync.asData?.value ?? const <RoutePointModel>[];
          final placeIds = (placesAsync.asData?.value ?? const [])
              .map((place) => place.id)
              .toList();
          return _RouteFormScaffold(
            route: route,
            initialPoints: points,
            initialPlaceIds: placeIds,
          );
        },
      ),
    );
  }
}

class _RouteFormScaffold extends StatelessWidget {
  const _RouteFormScaffold({
    this.route,
    this.initialPoints = const [],
    this.initialPlaceIds = const [],
  });

  final RoadRouteModel? route;
  final List<RoutePointModel> initialPoints;
  final List<String> initialPlaceIds;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(route == null ? 'Add Route' : 'Edit Route')),
      body: ListView(
        children: [
          ResponsivePage(
            child: _RouteForm(
              route: route,
              initialPoints: initialPoints,
              initialPlaceIds: initialPlaceIds,
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteForm extends ConsumerStatefulWidget {
  const _RouteForm({
    this.route,
    this.initialPoints = const [],
    this.initialPlaceIds = const [],
  });

  final RoadRouteModel? route;
  final List<RoutePointModel> initialPoints;
  final List<String> initialPlaceIds;

  @override
  ConsumerState<_RouteForm> createState() => _RouteFormState();
}

class _RouteFormState extends ConsumerState<_RouteForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _summary;
  late final TextEditingController _description;
  late final TextEditingController _region;
  late final TextEditingController _distance;
  late final TextEditingController _minutes;
  late final TextEditingController _tags;
  late final TextEditingController _pointLat;
  late final TextEditingController _pointLng;
  PlatformFile? _routeFile;
  late Set<String> _selectedPlaceIds;
  var _difficulty = 'easy';
  var _routeType = 'scenic';
  var _isScenic = true;
  var _isFeatured = false;
  var _isVisible = true;
  var _saving = false;
  late List<LatLng> _points;

  @override
  void initState() {
    super.initState();
    final route = widget.route;
    _title = TextEditingController(text: route?.title ?? '');
    _summary = TextEditingController(text: route?.summary ?? '');
    _description = TextEditingController(text: route?.description ?? '');
    _region = TextEditingController(text: route?.region ?? '');
    _distance = TextEditingController(
      text: route == null ? '' : route.distanceKm.toStringAsFixed(1),
    );
    _minutes = TextEditingController(
      text: route == null ? '' : route.estimatedMinutes.toString(),
    );
    _tags = TextEditingController(text: route?.tags.join(', ') ?? '');
    _pointLat = TextEditingController();
    _pointLng = TextEditingController();
    _difficulty = route?.difficulty ?? 'easy';
    _routeType = route?.routeType ?? 'scenic';
    _isScenic = route?.isScenic ?? true;
    _isFeatured = route?.isFeatured ?? false;
    _isVisible = route?.isVisible ?? true;
    _points = widget.initialPoints
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();
    _selectedPlaceIds = widget.initialPlaceIds.toSet();
  }

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _description.dispose();
    _region.dispose();
    _distance.dispose();
    _minutes.dispose();
    _tags.dispose();
    _pointLat.dispose();
    _pointLng.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Route title',
              prefixIcon: Icon(Icons.alt_route_rounded),
            ),
            validator: (value) =>
                Validators.requiredText(value, label: 'Route title'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _summary,
            decoration: const InputDecoration(
              labelText: 'Summary',
              prefixIcon: Icon(Icons.short_text_rounded),
            ),
            validator: (value) =>
                Validators.requiredText(value, label: 'Summary'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _description,
            decoration: const InputDecoration(
              labelText: 'Description',
              prefixIcon: Icon(Icons.notes_rounded),
            ),
            minLines: 4,
            maxLines: 8,
            validator: (value) =>
                Validators.requiredText(value, label: 'Description'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _region,
            decoration: const InputDecoration(
              labelText: 'Region',
              prefixIcon: Icon(Icons.terrain_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _distance,
                  decoration: const InputDecoration(labelText: 'Distance km'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _minutes,
                  decoration: const InputDecoration(
                    labelText: 'Travel minutes',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _difficulty,
                  decoration: const InputDecoration(labelText: 'Difficulty'),
                  items: const [
                    DropdownMenuItem(value: 'easy', child: Text('easy')),
                    DropdownMenuItem(
                      value: 'moderate',
                      child: Text('moderate'),
                    ),
                    DropdownMenuItem(value: 'hard', child: Text('hard')),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _difficulty = value);
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _routeType,
                  decoration: const InputDecoration(labelText: 'Route type'),
                  items: const [
                    DropdownMenuItem(value: 'scenic', child: Text('scenic')),
                    DropdownMenuItem(value: 'food', child: Text('food')),
                    DropdownMenuItem(
                      value: 'heritage',
                      child: Text('heritage'),
                    ),
                    DropdownMenuItem(
                      value: 'adventure',
                      child: Text('adventure'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _routeType = value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _tags,
            decoration: const InputDecoration(
              labelText: 'Tags',
              helperText: 'Comma separated tags',
              prefixIcon: Icon(Icons.tag_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _isScenic,
                  onChanged: (value) => setState(() => _isScenic = value),
                  title: const Text('Scenic route'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _isFeatured,
                  onChanged: (value) => setState(() => _isFeatured = value),
                  title: const Text('Featured route'),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  value: _isVisible,
                  onChanged: (value) => setState(() => _isVisible = value),
                  title: const Text('Visible in app'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Manual route points',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _pointLat,
                  decoration: const InputDecoration(labelText: 'Latitude'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _pointLng,
                  decoration: const InputDecoration(labelText: 'Longitude'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Add point',
                onPressed: _addPointFromFields,
                icon: const Icon(Icons.add_location_alt_rounded),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MapCoordinatePicker(
            selected: _points.isNotEmpty ? _points.last : null,
            onPicked: (point) => setState(() => _points.add(point)),
          ),
          const SizedBox(height: 10),
          if (_points.isEmpty)
            const Text('No route points added yet.')
          else ...[
            Text('${_points.length} route points ready'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (
                  var i = 0;
                  i < (_points.length > 24 ? 24 : _points.length);
                  i++
                )
                  InputChip(
                    label: Text(
                      '${i + 1}: ${_points[i].latitude.toStringAsFixed(3)}, ${_points[i].longitude.toStringAsFixed(3)}',
                    ),
                    onDeleted: () => setState(() => _points.removeAt(i)),
                  ),
                if (_points.length > 24)
                  Chip(label: Text('+${_points.length - 24} more')),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Text('Attached POIs', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ref
              .watch(adminPlacesProvider)
              .when(
                data: (places) => Column(
                  children: [
                    for (final place in places.take(12))
                      CheckboxListTile(
                        value: _selectedPlaceIds.contains(place.id),
                        onChanged: (checked) {
                          setState(() {
                            if (checked ?? false) {
                              _selectedPlaceIds.add(place.id);
                            } else {
                              _selectedPlaceIds.remove(place.id);
                            }
                          });
                        },
                        title: Text(place.title),
                        subtitle: Text(place.region ?? 'RoadLore place'),
                      ),
                  ],
                ),
                error: (error, stackTrace) => const SizedBox.shrink(),
                loading: () => const LinearProgressIndicator(),
              ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickRouteFile,
            icon: const Icon(Icons.upload_file_rounded),
            label: Text(
              _routeFile == null ? 'Upload GPX/KML/KMZ' : _routeFile!.name,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_rounded),
                  label: const Text('Save Route'),
                ),
              ),
              if (widget.route != null) ...[
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  tooltip: 'Delete route',
                  onPressed: _saving ? null : _delete,
                  icon: const Icon(Icons.delete_rounded),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _addPointFromFields() {
    final lat = double.tryParse(_pointLat.text);
    final lng = double.tryParse(_pointLng.text);
    if (lat == null || lng == null) return;
    setState(() {
      _points.add(LatLng(lat, lng));
      _pointLat.clear();
      _pointLng.clear();
    });
  }

  Future<void> _pickRouteFile() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['gpx', 'kml', 'kmz'],
      withData: true,
    );
    if (result != null && result.files.isNotEmpty) {
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null) {
        setState(() => _routeFile = file);
        return;
      }

      try {
        final parsed = ref
            .read(routeFileParserProvider)
            .parse(fileName: file.name, bytes: bytes);
        final nearbyPlaces = _nearbyAdminPlaceIds(parsed.points);

        setState(() {
          _routeFile = file;
          _points = parsed.points;
          _distance.text = parsed.distanceKm.toStringAsFixed(1);
          _selectedPlaceIds.addAll(nearbyPlaces);
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Parsed ${parsed.points.length} ${parsed.format} points'
                '${nearbyPlaces.isEmpty ? '' : ' and attached ${nearbyPlaces.length} nearby POIs'}.',
              ),
            ),
          );
        }
      } catch (error) {
        setState(() => _routeFile = file);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }
  }

  List<String> _nearbyAdminPlaceIds(List<LatLng> points) {
    final places = ref.read(adminPlacesProvider).asData?.value ?? const [];
    return placesAlongPolyline(
      places: places,
      polyline: points,
      thresholdKm: 8,
    ).map((match) => match.place.id).toList();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final start = _points.isNotEmpty ? _points.first : null;
      final end = _points.length > 1 ? _points.last : null;
      final payload = {
        'title': _title.text.trim(),
        'slug': slugify(_title.text),
        'summary': _summary.text.trim(),
        'description': _description.text.trim(),
        'region': _region.text.trim().isEmpty ? null : _region.text.trim(),
        'difficulty': _difficulty,
        'route_type': _routeType,
        'distance_km': double.tryParse(_distance.text) ?? 0,
        'estimated_minutes': int.tryParse(_minutes.text) ?? 0,
        'start_latitude': start?.latitude,
        'start_longitude': start?.longitude,
        'end_latitude': end?.latitude,
        'end_longitude': end?.longitude,
        'tags': _tags.text
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList(),
        'is_scenic': _isScenic,
        'is_featured': _isFeatured,
        'is_visible': _isVisible,
      };

      final repository = ref.read(routeRepositoryProvider);
      final saved = widget.route == null
          ? await repository.createRoute(payload)
          : await repository.updateRoute(widget.route!.id, payload);

      if (_points.isNotEmpty || widget.route == null) {
        final routePoints = [
          for (var i = 0; i < _points.length; i++)
            RoutePointModel(
              id: 'draft-$i',
              routeId: saved.id,
              latitude: _points[i].latitude,
              longitude: _points[i].longitude,
              sequence: i,
            ),
        ];
        await repository.replaceRoutePoints(
          routeId: saved.id,
          points: routePoints,
        );
      }

      await repository.replaceRoutePois(
        routeId: saved.id,
        placeIds: _selectedPlaceIds.toList(),
      );

      if (_routeFile?.bytes != null) {
        final url = await ref
            .read(storageServiceProvider)
            .uploadRouteAsset(
              routeId: saved.id,
              fileName: _routeFile!.name,
              bytes: _routeFile!.bytes!,
              contentType: 'application/octet-stream',
            );
        await repository.updateRoute(saved.id, {'source_file_url': url});
      }

      _invalidateAdmin(ref);
      if (mounted) context.go('/admin');
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final route = widget.route;
    if (route == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(routeRepositoryProvider).deleteRoute(route.id);
      _invalidateAdmin(ref);
      if (mounted) context.go('/admin');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _invalidateAdmin(WidgetRef ref) {
    ref.invalidate(adminStatsProvider);
    ref.invalidate(adminRoutesProvider);
    ref.invalidate(routesProvider);
    ref.invalidate(featuredRoutesProvider);
    ref.invalidate(realtimeRoutesProvider);
  }
}
