import 'package:flutter/material.dart';
import 'package:type4u_browser/models/tab_model.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class BrowserProvider extends ChangeNotifier {
  final List<TabModel> _tabs = [];
  int _currentTabIndex = -1;

  bool _isDarkMode = false;
  bool _isAdBlockEnabled = true;
  bool _isDataSaverEnabled = false;
  bool _isPcModeEnabled = false;
  bool _isAiAssistantOpen = false;

  List<TabModel> get tabs => _tabs;
  int get currentTabIndex => _currentTabIndex;
  TabModel? get currentTab => _currentTabIndex != -1 ? _tabs[_currentTabIndex] : null;

  bool get isDarkMode => _isDarkMode;
  bool get isAdBlockEnabled => _isAdBlockEnabled;
  bool get isDataSaverEnabled => _isDataSaverEnabled;
  bool get isPcModeEnabled => _isPcModeEnabled;
  bool get isAiAssistantOpen => _isAiAssistantOpen;

  BrowserProvider() {
    // Start with one home tab
    addTab(url: 'home');
  }

  void addTab({String url = 'home'}) {
    final newTab = TabModel(
      id: const Uuid().v4(),
      url: url,
      title: url == 'home' ? 'Home' : 'Loading...',
    );
    _tabs.add(newTab);
    _currentTabIndex = _tabs.length - 1;
    notifyListeners();
  }

  void closeTab(int index) {
    if (_tabs.length <= 1) {
      _tabs[0].url = 'home';
      _tabs[0].title = 'Home';
      _tabs[0].controller?.loadUrl(urlRequest: URLRequest(url: WebUri('about:blank')));
    } else {
      _tabs.removeAt(index);
      if (_currentTabIndex >= _tabs.length) {
        _currentTabIndex = _tabs.length - 1;
      }
    }
    notifyListeners();
  }

  void switchTab(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  void toggleAdBlock() {
    _isAdBlockEnabled = !_isAdBlockEnabled;
    _updateAllWebViews();
    notifyListeners();
  }

  void toggleDataSaver() {
    _isDataSaverEnabled = !_isDataSaverEnabled;
    _updateAllWebViews();
    notifyListeners();
  }

  void togglePcMode() {
    _isPcModeEnabled = !_isPcModeEnabled;
    _updateAllWebViews();
    notifyListeners();
  }

  void _updateAllWebViews() {
    for (var tab in _tabs) {
      if (tab.controller != null) {
        tab.controller!.setSettings(settings: getInAppWebViewSettings());
        tab.controller!.reload();
      }
    }
  }

  InAppWebViewSettings getInAppWebViewSettings() {
    List<ContentBlocker> blockers = [];

    if (_isAdBlockEnabled) {
      blockers.add(ContentBlocker(
        trigger: ContentBlockerTrigger(urlFilter: ".*google-analytics\\.com.*"),
        action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
      ));
      blockers.add(ContentBlocker(
        trigger: ContentBlockerTrigger(urlFilter: ".*googlesyndication\\.com.*"),
        action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
      ));
      blockers.add(ContentBlocker(
        trigger: ContentBlockerTrigger(urlFilter: ".*doubleclick\\.net.*"),
        action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
      ));
      blockers.add(ContentBlocker(
        trigger: ContentBlockerTrigger(urlFilter: ".*adservice\\.google\\.com.*"),
        action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
      ));
    }

    if (_isDataSaverEnabled) {
      blockers.add(ContentBlocker(
        trigger: ContentBlockerTrigger(resourceType: [
          ContentBlockerTriggerResourceType.IMAGE,
          ContentBlockerTriggerResourceType.MEDIA,
        ]),
        action: ContentBlockerAction(type: ContentBlockerActionType.BLOCK),
      ));
    }

    return InAppWebViewSettings(
      userAgent: _isPcModeEnabled
        ? "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
        : null,
      preferredContentMode: _isPcModeEnabled
        ? UserPreferredContentMode.DESKTOP
        : UserPreferredContentMode.MOBILE,
      contentBlockers: blockers,
      javaScriptEnabled: true,
      domStorageEnabled: true,
    );
  }

  void toggleAiAssistant() {
    _isAiAssistantOpen = !_isAiAssistantOpen;
    notifyListeners();
  }

  void setAiAssistant(bool isOpen) {
    _isAiAssistantOpen = isOpen;
    notifyListeners();
  }

  void goToHome() {
    if (currentTab != null) {
      currentTab!.url = 'home';
      currentTab!.title = 'Home';
      notifyListeners();
    }
  }
}
