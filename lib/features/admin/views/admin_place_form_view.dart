import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/providers/repository_providers.dart';
import '../../../core/providers/supabase_provider.dart';
import '../../../core/utils/slugify.dart';
import '../../../core/utils/validators.dart';
import '../../../models/place_model.dart';
import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/responsive_page.dart';
import '../../places/providers/place_providers.dart';
import '../providers/admin_providers.dart';
import '../widgets/admin_gate.dart';
import '../widgets/map_coordinate_picker.dart';

class AdminPlaceFormView extends ConsumerWidget {
  const AdminPlaceFormView({this.placeId, super.key});

  final String? placeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (placeId == null || placeId == 'new') {
      return const AdminGate(child: _PlaceFormScaffold());
    }

    final placeAsync = ref.watch(placeDetailProvider(placeId!));
    return AdminGate(
      child: AsyncValueView(
        value: placeAsync,
        isEmpty: (place) => place == null,
        data: (place) => _PlaceFormScaffold(place: place),
      ),
    );
  }
}

class _PlaceFormScaffold extends StatelessWidget {
  const _PlaceFormScaffold({this.place});

  final PlaceModel? place;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(place == null ? 'Add Place' : 'Edit Place')),
      body: ListView(
        children: [ResponsivePage(child: _PlaceForm(place: place))],
      ),
    );
  }
}

class _PlaceForm extends ConsumerStatefulWidget {
  const _PlaceForm({this.place});

  final PlaceModel? place;

  @override
  ConsumerState<_PlaceForm> createState() => _PlaceFormState();
}

class _PlaceFormState extends ConsumerState<_PlaceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _region;
  late final TextEditingController _latitude;
  late final TextEditingController _longitude;
  late final TextEditingController _tags;
  late final TextEditingController _safety;
  String? _categoryId;
  XFile? _image;
  var _isFeatured = false;
  var _isVisible = true;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    _title = TextEditingController(text: place?.title ?? '');
    _description = TextEditingController(text: place?.description ?? '');
    _region = TextEditingController(text: place?.region ?? '');
    _latitude = TextEditingController(
      text: place?.latitude.toStringAsFixed(6) ?? '',
    );
    _longitude = TextEditingController(
      text: place?.longitude.toStringAsFixed(6) ?? '',
    );
    _tags = TextEditingController(text: place?.tags.join(', ') ?? '');
    _safety = TextEditingController(text: place?.safetyNote ?? '');
    _categoryId = place?.categoryId;
    _isFeatured = place?.isFeatured ?? false;
    _isVisible = place?.isVisible ?? true;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _region.dispose();
    _latitude.dispose();
    _longitude.dispose();
    _tags.dispose();
    _safety.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminCategoriesProvider);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Place name',
              prefixIcon: Icon(Icons.place_rounded),
            ),
            validator: (value) =>
                Validators.requiredText(value, label: 'Place name'),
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
          categories.when(
            data: (items) => DropdownButtonFormField<String>(
              initialValue: _categoryId,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.local_offer_rounded),
              ),
              items: [
                for (final category in items)
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            error: (error, stackTrace) => const SizedBox.shrink(),
            loading: () => const LinearProgressIndicator(),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _latitude,
                  decoration: const InputDecoration(labelText: 'Latitude'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.coordinate(value, latitude: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _longitude,
                  decoration: const InputDecoration(labelText: 'Longitude'),
                  keyboardType: TextInputType.number,
                  validator: (value) =>
                      Validators.coordinate(value, latitude: false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          MapCoordinatePicker(
            selected: _selectedPoint,
            onPicked: (point) {
              setState(() {
                _latitude.text = point.latitude.toStringAsFixed(6);
                _longitude.text = point.longitude.toStringAsFixed(6);
              });
            },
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
          TextFormField(
            controller: _safety,
            decoration: const InputDecoration(
              labelText: 'Safety note',
              prefixIcon: Icon(Icons.health_and_safety_rounded),
            ),
            minLines: 2,
            maxLines: 4,
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: _isFeatured,
                  onChanged: (value) => setState(() => _isFeatured = value),
                  title: const Text('Featured place'),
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
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickImage,
            icon: const Icon(Icons.image_rounded),
            label: Text(_image == null ? 'Upload Image' : _image!.name),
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
                  label: const Text('Save Place'),
                ),
              ),
              if (widget.place != null) ...[
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  tooltip: 'Delete place',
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

  LatLng? get _selectedPoint {
    final lat = double.tryParse(_latitude.text);
    final lng = double.tryParse(_longitude.text);
    if (lat == null || lng == null) return null;
    return LatLng(lat, lng);
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1800,
      imageQuality: 86,
    );
    if (picked != null) setState(() => _image = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final payload = {
        'title': _title.text.trim(),
        'slug': slugify(_title.text),
        'description': _description.text.trim(),
        'region': _region.text.trim().isEmpty ? null : _region.text.trim(),
        'category_id': _categoryId,
        'latitude': double.parse(_latitude.text),
        'longitude': double.parse(_longitude.text),
        'tags': _tags.text
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList(),
        'safety_note': _safety.text.trim().isEmpty ? null : _safety.text.trim(),
        'is_featured': _isFeatured,
        'is_visible': _isVisible,
      };

      final repository = ref.read(placeRepositoryProvider);
      final saved = widget.place == null
          ? await repository.createPlace(payload)
          : await repository.updatePlace(widget.place!.id, payload);

      if (_image != null) {
        final bytes = await _image!.readAsBytes();
        final url = await ref
            .read(storageServiceProvider)
            .uploadPlaceImage(
              placeId: saved.id,
              fileName: _image!.name,
              bytes: bytes,
              contentType: _image!.mimeType ?? 'image/jpeg',
            );
        await repository.updatePlace(saved.id, {'hero_image_url': url});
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
    final place = widget.place;
    if (place == null) return;
    setState(() => _saving = true);
    try {
      await ref.read(placeRepositoryProvider).deletePlace(place.id);
      _invalidateAdmin(ref);
      if (mounted) context.go('/admin');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _invalidateAdmin(WidgetRef ref) {
    ref.invalidate(adminStatsProvider);
    ref.invalidate(adminPlacesProvider);
    ref.invalidate(placesProvider);
    ref.invalidate(featuredPlacesProvider);
    ref.invalidate(realtimePlacesProvider);
  }
}
