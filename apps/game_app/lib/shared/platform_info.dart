import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:store_domain/store_domain.dart';

// dart:io's `Platform` throws at runtime if actually queried on web —
// safe here only because every call site checks `kIsWeb` first and
// short-circuits before evaluating `Platform.isIOS`/`isAndroid`.
// ignore: avoid_web_libraries_in_flutter, unnecessary_import
import 'dart:io' show Platform;

/// Which store a purchase should route through — used both for
/// [PurchasePlatform] selection (Market) and picking which store's
/// rating-page URL to open (Profile's "rate us" card). One shared
/// detection point so the two features can never disagree about which
/// platform they think they're running on.
PurchasePlatform currentPurchasePlatform() {
  if (kIsWeb) return PurchasePlatform.web;
  if (Platform.isIOS) return PurchasePlatform.appStore;
  if (Platform.isAndroid) return PurchasePlatform.googlePlay;
  return PurchasePlatform.web;
}
