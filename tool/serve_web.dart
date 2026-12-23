import 'dart:io';

// Minimal static file server for the built Flutter web app.
// Usage: dart run tool/serve_web.dart [port] [rootDir]
Future<void> main(List<String> args) async {
  final port = args.isNotEmpty ? int.parse(args[0]) : 8123;
  final root = args.length > 1 ? args[1] : 'build/web';

  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('Serving $root at http://localhost:$port');

  await for (final request in server) {
    try {
      var path = request.uri.path;
      if (path == '/' || path.isEmpty) path = '/index.html';
      final file = File('$root$path');
      if (!file.existsSync()) {
        request.response.statusCode = HttpStatus.notFound;
        request.response.write('not found');
        await request.response.close();
        continue;
      }
      final contentType = switch (path.split('.').last) {
        'html' => 'text/html',
        'js' => 'application/javascript',
        'json' => 'application/json',
        'wasm' => 'application/wasm',
        'css' => 'text/css',
        'png' => 'image/png',
        'jpg' || 'jpeg' => 'image/jpeg',
        'svg' => 'image/svg+xml',
        'ttf' => 'font/ttf',
        'otf' => 'font/otf',
        'woff' => 'font/woff',
        'woff2' => 'font/woff2',
        'ico' => 'image/x-icon',
        'bin' => 'application/octet-stream',
        _ => 'application/octet-stream',
      };
      request.response.headers.contentType = ContentType.parse(contentType);
      await request.response.addStream(file.openRead());
      await request.response.close();
    } catch (error) {
      request.response.statusCode = HttpStatus.internalServerError;
      request.response.write('$error');
      await request.response.close();
    }
  }
}
