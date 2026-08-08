import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

import 'package:netflix/main.dart';
import 'package:netflix/viewmodels/main_navigation_controller.dart';
import 'package:netflix/views/home/widgets/movie_card.dart';
import 'package:netflix/views/main_navigation/widgets/custom_bottom_nav_bar.dart';
import 'package:netflix/views/movie_details/movie_details_view.dart';
import 'package:netflix/views/search/search_view.dart';
import 'package:netflix/views/video_player/video_player_view.dart';

/// 1x1 transparent PNG used as the "loaded" image in tests.
final Uint8List kTransparentImage = Uint8List.fromList(<int>[
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D,
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

/// Serves the transparent PNG for every request so network images load
/// deterministically in widget tests.
class _FakeImageHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _FakeHttpClient();
}

class _FakeHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Duration? connectionTimeout;

  @override
  Duration idleTimeout = const Duration(seconds: 15);

  @override
  int? maxConnectionsPerHost;

  @override
  String? userAgent;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _FakeHttpClientRequest();

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async =>
      _FakeHttpClientRequest();

  @override
  Future<HttpClientRequest> open(
    String method,
    String host,
    int port,
    String path,
  ) async =>
      _FakeHttpClientRequest();

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _FakeHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _FakeHttpClientResponse();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => kTransparentImage.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([kTransparentImage]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> bootApp(WidgetTester tester) async {
  await tester.pumpWidget(const MovieBoxApp());
  // Splash duration (3.8s) + route transition, then a settle frame.
  await tester.pump(const Duration(seconds: 4));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(() {
    HttpOverrides.global = _FakeImageHttpOverrides();
  });

  tearDownAll(() {
    HttpOverrides.global = null;
  });

  testWidgets('App boots through splash into main navigation',
      (WidgetTester tester) async {
    await bootApp(tester);

    expect(find.byType(CustomBottomNavBar), findsOneWidget);
    expect(find.byType(MovieCard), findsWidgets);
  });

  testWidgets('Navigates to movie details and video player',
      (WidgetTester tester) async {
    await bootApp(tester);

    // Scroll the home feed down so cards are clear of the floating top bar.
    await tester.dragFrom(const Offset(400, 300), const Offset(0, -350));
    await tester.pump(const Duration(milliseconds: 400));

    final firstCard = find.byType(MovieCard).first;
    expect(tester.getRect(firstCard).top, greaterThan(90));
    await tester.tap(firstCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.byType(MovieDetailsView), findsOneWidget);
    expect(find.text('Watch Now'), findsOneWidget);
    expect(find.text('Story'), findsOneWidget);
    expect(find.text('Cast'), findsOneWidget);

    Scrollable.ensureVisible(
      tester.element(find.text('Watch Now')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Watch Now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));

    expect(find.byType(VideoPlayerView), findsOneWidget);
    expect(find.text('4K HDR'), findsOneWidget);

    // Pop so the player's playback timer is cancelled before the test ends.
    Get.back();
    await tester.pump(const Duration(milliseconds: 600));
  });

  testWidgets('Switches between bottom nav tabs', (WidgetTester tester) async {
    await bootApp(tester);
    final navController = Get.find<MainNavigationController>();

    // My List tab
    await tester.tap(find.text('My List').last);
    await tester.pump(const Duration(milliseconds: 600));
    expect(navController.currentIndex.value, 2);
    expect(find.textContaining('movies saved'), findsOneWidget);

    // Downloads tab
    await tester.tap(find.text('Downloads').last);
    await tester.pump(const Duration(milliseconds: 600));
    expect(navController.currentIndex.value, 3);
    expect(find.text('You are offline'), findsOneWidget);

    // Profile tab
    await tester.tap(find.text('Profile').last);
    await tester.pump(const Duration(milliseconds: 600));
    expect(navController.currentIndex.value, 4);
    expect(find.text('Alex Morgan'), findsOneWidget);

    // Search tab
    await tester.tap(find.text('Search').last);
    await tester.pump(const Duration(milliseconds: 600));
    expect(navController.currentIndex.value, 1);
    expect(find.text('Trending Searches'), findsOneWidget);
    expect(find.byType(SearchView), findsOneWidget);
  });
}
