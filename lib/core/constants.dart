abstract final class AppConstants {
  static const String appName = 'CivicPulse';
  static const String clientsAssetPath = 'assets/data/political_clients.json';

  static const String dbName = 'civic_pulse.db';
  static const String grievancesTable = 'grievances';

  static const String apiBaseUrl = 'https://api.civicpulse.local/v1';
  static const String grievancesEndpoint = '/grievances';

  static const List<String> issueCategories = [
    'Water Supply',
    'Roads & Drainage',
    'Electricity',
    'Healthcare',
    'Sanitation',
    'Street Lights',
    'Public Safety',
    'Education',
    'Other',
  ];
}
