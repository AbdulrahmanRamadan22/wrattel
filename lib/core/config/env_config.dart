class EnvConfig {
  EnvConfig._();

  /// Agora App ID
  static const String agoraAppId = String.fromEnvironment(
    'AGORA_APP_ID',
    defaultValue: '6682980a1c8948ad945fcf00ee47a4c1',
  );

  /// API Base URL
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://wartil.com/api/',
  );

  /// Pusher API Key
  static const String pusherKey = String.fromEnvironment(
    'PUSHER_KEY',
    defaultValue: '59ebef9ba8db4e38530b',
  );

  /// Pusher Cluster
  static const String pusherCluster = String.fromEnvironment(
    'PUSHER_CLUSTER',
    defaultValue: 'eu',
  );

  /// Pusher Channel for teacher status
  static const String pusherTeacherStatusChannel = String.fromEnvironment(
    'PUSHER_TEACHER_STATUS_CHANNEL',
    defaultValue: 'teachers-status',
  );

  /// Pusher Event for teacher status update
  static const String pusherTeacherStatusEvent = String.fromEnvironment(
    'PUSHER_TEACHER_STATUS_EVENT',
    defaultValue: 'status.changed',
  );
}