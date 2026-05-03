import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:type4u_browser/providers/browser_provider.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final browserProvider = Provider.of<BrowserProvider>(context);
    final isDark = browserProvider.isDarkMode;

    return Container(
      color: isDark ? Colors.black : Colors.white,
      child: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 100,
              ),
              const SizedBox(height: 20),
              Text(
                'Type4U Browser',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.green,
                ),
              ),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search or enter URL',
                    prefixIcon: const Icon(FontAwesomeIcons.magnifyingGlass),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: isDark ? Colors.grey[800] : Colors.grey[200],
                  ),
                  onSubmitted: (value) {
                    String url = value;
                    if (!url.startsWith('http')) {
                      url = 'https://www.google.com/search?q=$value';
                    }
                    browserProvider.currentTab?.controller?.loadUrl(
                      urlRequest: URLRequest(url: WebUri(url)),
                    );
                  },
                ),
              ),
              const SizedBox(height: 40),
              Wrap(
                spacing: 20,
                runSpacing: 20,
                alignment: WrapAlignment.center,
                children: [
                  _ShortcutItem(
                    icon: FontAwesomeIcons.google,
                    label: 'Google',
                    url: 'https://www.google.com',
                    color: Colors.red,
                  ),
                  _ShortcutItem(
                    icon: FontAwesomeIcons.youtube,
                    label: 'YouTube',
                    url: 'https://www.youtube.com',
                    color: Colors.red,
                  ),
                  _ShortcutItem(
                    icon: FontAwesomeIcons.facebook,
                    label: 'Facebook',
                    url: 'https://www.facebook.com',
                    color: Colors.blue,
                  ),
                  _ShortcutItem(
                    icon: FontAwesomeIcons.robot,
                    label: 'Pakoda AI',
                    url: 'https://chat-pakoda-ai.type4u.qzz.io',
                    color: Colors.green,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShortcutItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String url;
  final Color color;

  const _ShortcutItem({
    required this.icon,
    required this.label,
    required this.url,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final browserProvider = Provider.of<BrowserProvider>(context, listen: false);
    final isDark = browserProvider.isDarkMode;

    return GestureDetector(
      onTap: () {
        browserProvider.currentTab?.controller?.loadUrl(
          urlRequest: URLRequest(url: WebUri(url)),
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: isDark ? Colors.grey[900] : Colors.grey[100],
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: FaIcon(icon, color: color, size: 30),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }
}
