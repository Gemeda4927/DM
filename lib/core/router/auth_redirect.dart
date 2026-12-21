import 'route_paths.dart';

/// Where to send the user instead of [location], or `null` to allow it.
String? authRedirect({
  required String location,
  required bool signedIn,
  required bool codeRequested,
}) {
  final onAuthPage =
      location == RoutePaths.login || location.startsWith('/login/');
  if (signedIn) return onAuthPage ? RoutePaths.shop : null;
  if (!onAuthPage) return RoutePaths.login;
  if (location == RoutePaths.verifyCode && !codeRequested) {
    return RoutePaths.login;
  }
  return null;
}
