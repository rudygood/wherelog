import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import '../settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final svc = SettingsService();
  String theme = 'system';
  List<String> tabOrder = ['Storage Items', 'Inventory Items', 'Places of Interest'];
  bool confirmDelete = true;
  bool showIntro = true;
  int _pressedIndex = -1;

  static const List<String> kTabDisplayNames = [
    'Storage Items',
    'Inventory Items',
    'Places of Interest',
  ];

  static const Map<String, String> _legacyToDisplay = {
    'Storage': 'Storage Items',
    'Inventory': 'Inventory Items',
    'POI': 'Places of Interest',
    'Storage Items': 'Storage Items',
    'Home Inventory': 'Inventory Items',
    'Personal Inventory': 'Inventory Items',
    'Places of Interest': 'Places of Interest',
  };

  List<String> _normalize(List<String> raw) {
    if (raw.length != 3) return List<String>.from(kTabDisplayNames);
    final mapped = raw.map((e) => _legacyToDisplay[e.trim()] ?? e).toList();
    final validSet = kTabDisplayNames.toSet();
    if (mapped.every((e) => validSet.contains(e)) && mapped.toSet().length == 3) {
      return mapped;
    }
    return List<String>.from(kTabDisplayNames);
  }

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    theme = await svc.getTheme();
    final stored = await svc.getTabOrder();
    tabOrder = _normalize(stored);
    confirmDelete = await svc.getConfirmDelete();
    showIntro = await svc.getShowIntro();
    setState(() {});
  }

  // Dark mode (2026-11-12): persist the choice AND tell the app, so the
  // theme changes the moment the button is tapped.
  void _setTheme(String v) {
    setState(() => theme = v);
    svc.setTheme(v);
    AppTheme.modeNotifier.value = AppTheme.modeFromString(v);
  }

  Widget _buildThemeButton({required String label, required bool selected, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 8),
      child: ElevatedButton(
        onPressed: onTap,
        style: selected ? AppButton.primarySmall : AppButton.secondarySmall,
        child: Text(label),
      ),
    );
  }

  Widget _buildReorderableArea() {
    // Horizontal tab row (2026-11-13): the three tabs imitate the main
    // page's tab tops — rounded top corners, square bottom corners —
    // laid out horizontally and dragged left or right to reorder. All
    // three wear a border, which is what marks them as movable pieces
    // rather than an active tab set (there only the selected tab has
    // one). The two-headed arrow underneath is the sliding cue. No
    // Reorder mode, no numbers, no drag handles: the row is the
    // control, always draggable.
    //
    // The row sits in a fixed-height box on purpose: a horizontal
    // reorderable list inside a vertically scrolling page has no
    // height of its own to take, and without the bound the page
    // comes up blank (2026-11-13).
    Widget buildTab(String label, int idx) {
      final isPressed = _pressedIndex == idx;
      final twoLine = label.replaceFirstMapped(
          RegExp(r' (\S+)$'), (m) => '\n${m[1]}');
      final tabWidth = (MediaQuery.of(context).size.width - 32 - 12) / 3;
      return SizedBox(
        width: tabWidth,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              topRight: Radius.circular(12),
            ),
            border: Border.all(
                color: isPressed ? AppColors.buttonBg : AppColors.border,
                width: isPressed ? 1.4 : AppBorder.width),
            boxShadow: isPressed
                ? [BoxShadow(color: AppColors.shadowSoft, blurRadius: 8, offset: const Offset(0, 3))]
                : [],
          ),
          transform: isPressed ? (Matrix4.identity()..translate(0.0, -1.5, 0.0)..scale(1.02)) : Matrix4.identity(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Text(twoLine, style: AppText.input, textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: ReorderableListView.builder(
          shrinkWrap: true,
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          proxyDecorator: (child, index, animation) {
            return AnimatedBuilder(
              animation: animation,
              builder: (context, _) {
                final t = Curves.easeOut.transform(animation.value);
                return Transform.scale(
                  scale: 1.0 + (t * 0.05),
                  child: Material(
                    elevation: 12 + (t * 8),
                    shadowColor: AppColors.shadowMedium,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                    child: child,
                  ),
                );
              },
              child: child,
            );
          },
          itemCount: tabOrder.length,
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (newIndex > oldIndex) newIndex--;
              final item = tabOrder.removeAt(oldIndex);
              tabOrder.insert(newIndex, item);
              _pressedIndex = -1;
            });
            svc.setTabOrder(tabOrder);
          },
          itemBuilder: (context, index) {
            final label = tabOrder[index];
            return Padding(
              key: ValueKey(label),
              padding: EdgeInsets.only(right: index < tabOrder.length - 1 ? 6 : 0),
              child: Listener(
                onPointerDown: (_) => setState(() => _pressedIndex = index),
                onPointerUp: (_) => setState(() => _pressedIndex = -1),
                onPointerCancel: (_) => setState(() => _pressedIndex = -1),
                child: ReorderableDragStartListener(
                  index: index,
                  child: buildTab(label, index),
                ),
              ),
            );
          },
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Icon(Icons.swap_horiz, size: 22, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(screenName: 'App Settings'),
      backgroundColor: AppColors.scaffold,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
           Text('DISPLAY MODE', style: AppText.dialogSection),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.start,
            children: [
              _buildThemeButton(label: 'System', selected: theme=='system', onTap: () => _setTheme('system')),
              _buildThemeButton(label: 'Light', selected: theme=='light', onTap: () => _setTheme('light')),
              _buildThemeButton(label: 'Dark', selected: theme=='dark', onTap: () => _setTheme('dark')),
            ],
          ),

          AppDivider.horizontal,

           Text('MAIN SCREEN TAB ORDER', style: AppText.dialogSection),
          const SizedBox(height: 4),
           Text('Drag the tabs left or right to change their order.', style: AppText.dialog),
          const SizedBox(height: 12),
          _buildReorderableArea(),

          AppDivider.horizontal,

          SwitchListTile(
            title:  Text('CONFIRM DELETES', style: AppText.dialogSection),
            subtitle:  Text('Ask for confirmation before deleting information', style: AppText.dialog),
            value: confirmDelete,
            activeColor: AppColors.white,
            activeTrackColor: AppColors.buttonBg,
            inactiveThumbColor: AppColors.white,
            inactiveTrackColor: AppColors.border,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) async {
              if (!v) {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    backgroundColor: AppColors.card,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppBorder.radius), side: AppBorder.side),
                    alignment: Alignment.topCenter,
        insetPadding: EdgeInsets.fromLTRB(40, MediaQuery.of(context).padding.top, 40, 24),
        titlePadding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
        title:  Text('TURN OFF DELETE CONFIRMATION?', style: AppText.dialogTitle),
                    content:  Text('If off, items are deleted immediately with no undo.', style: AppText.dialogAlert),
                    actions: [
                      TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text('Cancel')),
                      ElevatedButton(onPressed: ()=>Navigator.pop(context,true), style: AppButton.primary, child: const Text('Turn Off Anyway')),
                    ],
                  ),
                );
                if (ok != true) return;
              }
              setState(()=>confirmDelete=v);
              svc.setConfirmDelete(v);
            },
          ),

          // Intro (2026-11-16, build 33): the introduction shows on
          // launch while this is on. Turning it off here is the way
          // back on after "Turn off intro" in the tour itself.
          SwitchListTile(
            title:  Text('INTRO', style: AppText.dialogSection),
            subtitle:  Text('Show the introduction when WhereLog opens', style: AppText.dialog),
            value: showIntro,
            activeColor: AppColors.white,
            activeTrackColor: AppColors.buttonBg,
            inactiveThumbColor: AppColors.white,
            inactiveTrackColor: AppColors.border,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) async {
              setState(()=>showIntro=v);
              svc.setShowIntro(v);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
