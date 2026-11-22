class AppConstants {
  AppConstants._();

  static const String appName = 'Resolve aí';
  static const String appSubtitle = 'Chamados de manutenção predial';
  static const String ticketCodePrefix = 'CHM-';
  static const int initialTicketNumber = 2001;
  static const String unassignedLabel = 'Não atribuído';
  static const int minDescriptionLength = 10;
  static const int minPasswordLength = 4;
  static const String monoFontFamily = 'monospace';
  static const List<String> defaultCategories = [
    'Hidráulica',
    'Elétrica',
    'Climatização',
    'Infraestrutura',
    'TI',
  ];
}
