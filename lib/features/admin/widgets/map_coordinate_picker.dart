import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../map/widgets/road_lore_map.dart';

class MapCoordinatePicker extends StatelessWidget {
  const MapCoordinatePicker({
    required this.onPicked,
    this.selected,
    this.height = 240,
    super.key,
  });

  final ValueChanged<LatLng> onPicked;
  final LatLng? selected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            RoadLoreMap(initialCenter: selected, onTap: onPicked),
            if (selected != null)
              Center(
                child: Icon(
                  Icons.add_location_alt_rounded,
                  color: theme.colorScheme.secondary,
                  size: 42,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
