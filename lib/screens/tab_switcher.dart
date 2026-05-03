import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:type4u_browser/providers/browser_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class TabSwitcher extends StatelessWidget {
  const TabSwitcher({super.key});

  @override
  Widget build(BuildContext context) {
    final browserProvider = Provider.of<BrowserProvider>(context);
    final isDark = browserProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      appBar: AppBar(
        title: const Text('Tabs', style: TextStyle(color: Colors.white)),
        backgroundColor: isDark ? Colors.grey[900] : Colors.green,
        actions: [
          IconButton(
            icon: const Icon(FontAwesomeIcons.plus, color: Colors.white),
            onPressed: () {
              browserProvider.addTab();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.8,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: browserProvider.tabs.length,
        itemBuilder: (context, index) {
          final tab = browserProvider.tabs[index];
          final isSelected = browserProvider.currentTabIndex == index;

          return GestureDetector(
            onTap: () {
              browserProvider.switchTab(index);
              Navigator.pop(context);
            },
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Colors.green : Colors.grey,
                  width: isSelected ? 3 : 1,
                ),
                borderRadius: BorderRadius.circular(10),
                color: isDark ? Colors.grey[850] : Colors.grey[100],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            tab.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => browserProvider.closeTab(index),
                          child: const Icon(FontAwesomeIcons.xmark, size: 16),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: FaIcon(
                        FontAwesomeIcons.earthAmericas,
                        size: 50,
                        color: isDark ? Colors.white24 : Colors.green.withOpacity(0.1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
