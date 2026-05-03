import 'package:flutter_inappwebview/flutter_inappwebview.dart';

class TabModel {
  final String id;
  String url;
  String title;
  InAppWebViewController? controller;
  Favicon? favicon;

  TabModel({
    required this.id,
    this.url = 'about:blank',
    this.title = 'New Tab',
    this.controller,
    this.favicon,
  });
}
