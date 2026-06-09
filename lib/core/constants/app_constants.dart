class AppConstants {
  const AppConstants._();

  static const appName = 'RoadLore';
  static const appTagline = 'Curated roads. Hidden places. Meaningful miles.';

  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ffkrgagwnxbjovqchkoi.supabase.co',
  );

  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable__QVC8wBelF8sHHXwiLFBsw_sFUjgki_',
  );

  static const osmTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const osmAttribution = 'OpenStreetMap contributors';
  static const roadLoreUserAgent = 'com.roadlore.app';

  static const defaultLatitude = 32.2432;
  static const defaultLongitude = 77.1892;
  static const defaultZoom = 10.0;

  static const mediaBucket = 'roadlore-media';
  static const routeFilesBucket = 'route-files';
}
