import 'package:package_info_plus/package_info_plus.dart';

/// 앱 정보 유틸리티
///
/// 앱 버전, 빌드 번호 등을 가져옵니다.
class AppInfo {
  static PackageInfo? _cachedInfo;

  /// 앱 버전 정보 가져오기 (캐시됨)
  static Future<PackageInfo> getPackageInfo() async {
    _cachedInfo ??= await PackageInfo.fromPlatform();
    return _cachedInfo!;
  }

  /// 버전 문자열 (예: "1.0.0")
  static Future<String> getVersion() async {
    final info = await getPackageInfo();
    return info.version;
  }

  /// 빌드 번호 (예: "1")
  static Future<String> getBuildNumber() async {
    final info = await getPackageInfo();
    return info.buildNumber;
  }

  /// 전체 버전 문자열 (예: "1.0.0 (1)")
  static Future<String> getVersionString() async {
    final version = await getVersion();
    final build = await getBuildNumber();
    return '$version ($build)';
  }

  /// 앱 이름
  static Future<String> getAppName() async {
    final info = await getPackageInfo();
    return info.appName;
  }

  /// 패키지명
  static Future<String> getPackageName() async {
    final info = await getPackageInfo();
    return info.packageName;
  }
}
