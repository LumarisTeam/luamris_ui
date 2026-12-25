import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:luamris_ui/luamris_ui.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import 'components_page.dart';
import 'showcase_page.dart';
import 'style_page.dart';

/// The three parts of the example, switched with a [McBottomBar].
class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: const [ComponentsPage(), StylePage(), ShowcasePage()],
      ),
      bottomNavigationBar: McBottomBar(
        selectedIndex: _index,
        onItemSelected: (index) => setState(() => _index = index),
        items: const [
          McBottomBarItem(
            icon: Icon(CupertinoIcons.square_grid_2x2),
            selectedIcon: Icon(CupertinoIcons.square_grid_2x2_fill),
            label: '组件',
          ),
          McBottomBarItem(
            icon: Icon(CupertinoIcons.paintbrush),
            selectedIcon: Icon(CupertinoIcons.paintbrush_fill),
            label: '样式',
          ),
          McBottomBarItem(icon: Icon(CupertinoIcons.sparkles), label: '综合'),
        ],
      ),
    );
  }
}
