class AppVersion {
  final String versionName;
  final int versionCode;
  final bool isMandatory;
  final int minRequiredVersion;
  final String releaseNotes;
  final String? developerNotes;
  final bool isActive;
  final String targetPlatform;

  AppVersion({
    required this.versionName,
    required this.versionCode,
    required this.isMandatory,
    required this.minRequiredVersion,
    required this.releaseNotes,
    this.developerNotes,
    required this.isActive,
    required this.targetPlatform,
  });

  factory AppVersion.fromMap(Map<String, dynamic> data) {
    return AppVersion(
      versionName: data['version_name'] ?? '',
      versionCode: data['version_code'] ?? 0,
      isMandatory: data['is_mandatory'] ?? false,
      minRequiredVersion: data['min_required_version'] ?? 0,
      releaseNotes: data['release_notes'] ?? '',
      developerNotes: data['developer_notes'],
      isActive: data['is_active'] ?? true,
      targetPlatform: data['target_platform'] ?? 'both',
    );
  }
}