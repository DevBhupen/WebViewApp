import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: true,
      title: 'WebView App',
      theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            brightness: Brightness.light,
            seedColor: Colors.blue,
          ),
          datePickerTheme: const DatePickerThemeData(
            headerBackgroundColor: Colors.blue,
            headerForegroundColor: Colors.white,
            backgroundColor: Color.fromRGBO(214, 214, 214, 1),
            dayStyle: TextStyle(
              color: Colors.white,
              fontSize: 14.0,
              fontWeight: FontWeight.w400,
            ),
          ),
          appBarTheme: const AppBarTheme(
            iconTheme: IconThemeData(
              color: Colors.white,
            ),
          ),
          checkboxTheme: CheckboxThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: Colors.white,
          progressIndicatorTheme: const ProgressIndicatorThemeData(
            color: Colors.blue,
          )
          // ),
          ),
      home: const URLInputPage(),
    );
  }
}

class URLInputPage extends StatefulWidget {
  const URLInputPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _URLInputPageState createState() => _URLInputPageState();
}

class _URLInputPageState extends State<URLInputPage> {
  final TextEditingController _urlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  GoogleSignIn googleSignIn = GoogleSignIn();
  void signIn(BuildContext context) async {
    try {
      var account = await googleSignIn.signIn();
      showSnackBar('Signed in successfully: ${account?.displayName ?? ''}');
      log(account.toString());
    } catch (e) {
      log(e.toString());
      showSnackBar(e.toString());
    }
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.blue,
      ),
    );
  }

  void _navigateToWebView(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => WebViewPage(url: _urlController.text.trim()),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // URL input field with improved styling
                TextFormField(
                  controller: _urlController,
                  decoration: InputDecoration(
                    labelText: 'Web URL',
                    hintText: 'e.g. https://www.example.com',
                    prefixIcon: const Icon(Icons.link),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[100],
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 20),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a URL';
                    }
                    if (!(Uri.tryParse(value)?.hasAbsolutePath ?? false)) {
                      return 'Enter a valid URL';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Open WebView button with improved style
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () => _navigateToWebView(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 50),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Text(
                          'Open WebView',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                SSOButton(
                  onTap: () {
                    signIn(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class WebViewPage extends StatefulWidget {
  final String url;

  const WebViewPage({super.key, required this.url});

  @override
  // ignore: library_private_types_in_public_api
  _WebViewPageState createState() => _WebViewPageState();
}

class _WebViewPageState extends State<WebViewPage> {
  late InAppWebViewController _webViewController;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // ignore: deprecated_member_use
      child: WillPopScope(
        onWillPop: () async {
          // Check if WebView can navigate back
          if (await _webViewController.canGoBack()) {
            _webViewController.goBack();
            return false; // Prevent popping the route
          }
          return true; // Allow popping the route
        },
        child: Scaffold(
          body: InAppWebView(
            onZoomScaleChanged: (controller, oldScale, newScale) {
              controller.zoomBy(zoomFactor: 0);
            },
            initialUrlRequest: URLRequest(
              // url: WebUri.uri(widget.url.startsWith("https://")
              //     ? Uri.https(widget.url)
              //     : Uri.http(widget.url))),
              url: WebUri(normalizeUrl(widget.url)),
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              upgradeKnownHostsToHTTPS: false,
              builtInZoomControls: false,
              displayZoomControls: false,
              useWideViewPort: false,
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
            onLoadStart: (controller, url) {
              controller.evaluateJavascript(source: '''
document.querySelector('meta[name="viewport"]').setAttribute('content', 'width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no');
''');
            },
            onLoadStop: (controller, url) {},
          ),
        ),
      ),
    );
  }

  String normalizeUrl(String input) {
    final s = input.trim();

    // already http/https
    if (s.startsWith('http://') || s.startsWith('https://')) return s;

    // protocol-relative (starts with //)
    if (s.startsWith('//')) return 'http:$s';

    // another valid scheme (file://, about:, etc.) – let it pass
    final hasAnyScheme = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.\-]*://').hasMatch(s);
    if (hasAnyScheme) return s;

    // assume host[:port][/path]
    return 'http://$s';
  }
}

class SSOButton extends StatelessWidget {
  const SSOButton({
    super.key,
    required this.onTap,
  });
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        onTap();
      },
      child: Container(
        width: 95,
        height: 50,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Center(
          child: Icon(Icons.login, size: 30),
        ),
      ),
    );
  }
}
