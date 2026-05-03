import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:type4u_browser/providers/browser_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import 'dart:async';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:type4u_browser/screens/home_screen.dart';
import 'package:type4u_browser/screens/tab_switcher.dart';
import 'package:url_launcher/url_launcher.dart';

class MainBrowserScreen extends StatefulWidget {
  const MainBrowserScreen({super.key});

  @override
  State<MainBrowserScreen> createState() => _MainBrowserScreenState();
}

class _MainBrowserScreenState extends State<MainBrowserScreen> {
  late Timer _timer;
  String _currentTime = '';
  String _currentDate = '';

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) => _updateTime());
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = DateFormat('H:mm').format(now);
      _currentDate = DateFormat('d/MM/yyyy').format(now);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final browserProvider = Provider.of<BrowserProvider>(context);
    final isDark = browserProvider.isDarkMode;

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            AppBar(
              title: const Text('Type4U AI Assistant', style: TextStyle(color: Colors.white)),
              automaticallyImplyLeading: false,
              backgroundColor: isDark ? Colors.grey[900] : Colors.green,
            ),
            Expanded(
              child: InAppWebView(
                initialUrlRequest: URLRequest(url: WebUri('https://chat-pakoda-ai.type4u.qzz.io')),
              ),
            ),
          ],
        ),
      ),
      onDrawerChanged: (isOpen) {
        browserProvider.setAiAssistant(isOpen);
      },
      body: Column(
        children: [
          _buildTopBar(browserProvider),
          if (browserProvider.isPcModeEnabled) _buildDesktopTabBar(browserProvider),
          Expanded(
            child: Stack(
              children: browserProvider.tabs.asMap().entries.map((entry) {
                int index = entry.key;
                var tab = entry.value;
                return Offstage(
                  offstage: index != browserProvider.currentTabIndex,
                  child: tab.url == 'home'
                    ? const HomeScreen()
                    : InAppWebView(
                        initialUrlRequest: URLRequest(url: WebUri(tab.url)),
                        initialSettings: browserProvider.getInAppWebViewSettings(),
                        onWebViewCreated: (controller) {
                          tab.controller = controller;
                        },
                        onLoadStart: (controller, url) {
                          setState(() {
                            tab.url = url.toString();
                          });
                        },
                        onLoadStop: (controller, url) {
                          setState(() {
                            tab.url = url.toString();
                          });
                          controller.getTitle().then((title) {
                            setState(() {
                              tab.title = title ?? 'No Title';
                            });
                          });
                        },
                      ),
                );
              }).toList(),
            ),
          ),
          _buildBottomNavBar(browserProvider),
        ],
      ),
    );
  }

  Widget _buildTopBar(BrowserProvider provider) {
    final isDark = provider.isDarkMode;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 40, 10, 10),
      color: isDark ? Colors.grey[900] : Colors.green,
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 15,
                backgroundImage: AssetImage('assets/images/profile_icon.png'),
                backgroundColor: Colors.white,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_currentTime, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text(_currentDate, style: const TextStyle(color: Colors.white70, fontSize: 10)),
                ],
              ),
              const Spacer(),
              _buildToggleIcon(FontAwesomeIcons.moon, provider.isDarkMode, provider.toggleDarkMode),
              _buildToggleIcon(FontAwesomeIcons.shieldHalved, provider.isAdBlockEnabled, provider.toggleAdBlock),
              _buildToggleIcon(FontAwesomeIcons.gaugeHigh, provider.isDataSaverEnabled, provider.toggleDataSaver),
              _buildToggleIcon(FontAwesomeIcons.robot, provider.isAiAssistantOpen, () {
                if (Scaffold.of(context).isDrawerOpen) {
                  Navigator.pop(context);
                } else {
                  Scaffold.of(context).openDrawer();
                }
              }),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleIcon(IconData icon, bool isActive, VoidCallback onTap) {
    return Builder(builder: (context) {
      return IconButton(
        icon: FaIcon(icon, color: isActive ? Colors.orange : Colors.white, size: 18),
        onPressed: onTap,
      );
    });
  }

  Widget _buildDesktopTabBar(BrowserProvider provider) {
    return Container(
      height: 40,
      color: provider.isDarkMode ? Colors.grey[850] : Colors.grey[300],
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: provider.tabs.length,
        itemBuilder: (context, index) {
          final tab = provider.tabs[index];
          final isSelected = provider.currentTabIndex == index;
          return GestureDetector(
            onTap: () => provider.switchTab(index),
            child: Container(
              width: 150,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: isSelected
                  ? (provider.isDarkMode ? Colors.black : Colors.white)
                  : Colors.transparent,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tab.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: provider.isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => provider.closeTab(index),
                    child: const Icon(FontAwesomeIcons.xmark, size: 12),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomNavBar(BrowserProvider provider) {
    final isDark = provider.isDarkMode;
    return Container(
      height: 50,
      color: isDark ? Colors.grey[900] : Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: Icon(FontAwesomeIcons.chevronLeft, color: isDark ? Colors.white : Colors.green),
            onPressed: () => provider.currentTab?.controller?.goBack(),
          ),
          IconButton(
            icon: Icon(FontAwesomeIcons.chevronRight, color: isDark ? Colors.white : Colors.green),
            onPressed: () => provider.currentTab?.controller?.goForward(),
          ),
          IconButton(
            icon: Icon(FontAwesomeIcons.rotate, color: isDark ? Colors.white : Colors.green),
            onPressed: () => provider.currentTab?.controller?.reload(),
          ),
          IconButton(
            icon: Icon(FontAwesomeIcons.house, color: isDark ? Colors.white : Colors.green),
            onPressed: () => provider.goToHome(),
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(FontAwesomeIcons.square, color: isDark ? Colors.white : Colors.green),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const TabSwitcher()));
                },
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Text(
                  provider.tabs.length.toString(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.green,
                  ),
                ),
              ),
            ],
          ),
          PopupMenuButton<String>(
            icon: Icon(FontAwesomeIcons.ellipsisVertical, color: isDark ? Colors.white : Colors.green),
            onSelected: (value) async {
              if (value == 'pc_mode') {
                provider.togglePcMode();
              } else if (value == 'donate') {
                // Placeholder
              } else if (value == 'support') {
                // Placeholder
              } else if (value == 'ads') {
                await launchUrl(Uri.parse('https://type4u.qzz.io/'));
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'pc_mode',
                child: Row(
                  children: [
                    const Icon(FontAwesomeIcons.desktop, size: 16),
                    const SizedBox(width: 10),
                    Text(provider.isPcModeEnabled ? 'Mobile Mode' : 'Super Computer Mode'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem(
                enabled: false,
                child: Text('Support ❤️', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const PopupMenuItem(
                value: 'donate',
                child: Text('Donate ₹'),
              ),
              const PopupMenuItem(
                value: 'support',
                child: Text('Visit Support'),
              ),
              const PopupMenuItem(
                value: 'ads',
                child: Text('#ad view ads'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
