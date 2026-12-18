import 'dart:math' as math;
import 'dart:ui' as ui;
​import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skystream/l10n/generated/app_localizations.dart';
​import '../focus/app_focus.dart';
import 'matte_glass_pill.dart';
​class CustomBottomNavBar extends StatefulWidget {
final int currentIndex;
final void Function(int) onTap;
​const CustomBottomNavBar({
super.key,
required this.currentIndex,
required this.onTap,
});
​static const double height = 64;
​/// The pill's offset from the screen bottom (matching 4c-app convention).
static double bottomInsetFor(BuildContext context) =>
math.max(MediaQuery.viewPaddingOf(context).bottom - 8, 12);
​@override
State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}
​class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
double? _dragOffset;
int? _dragPreviewIndex;
​int _indexForPosition(double dx, double tabWidth, int count) {
if (tabWidth <= 0) return widget.currentIndex.clamp(0, count - 1);
return (dx / tabWidth).floor().clamp(0, count - 1);
}
​void _updateDrag(double dx, double tabWidth, int count) {
final nextIndex = _indexForPosition(dx, tabWidth, count);
if (_dragPreviewIndex != null && _dragPreviewIndex != nextIndex) {
HapticFeedback.selectionClick();
}
setState(() {
_dragOffset = dx;
_dragPreviewIndex = nextIndex;
});
}
​void _finishDrag() {
final targetIndex = _dragPreviewIndex;
setState(() {
_dragOffset = null;
_dragPreviewIndex = null;
});
if (targetIndex != null && targetIndex != widget.currentIndex) {
HapticFeedback.selectionClick();
widget.onTap(targetIndex);
}
}
​void _cancelDrag() {
setState(() {
_dragOffset = null;
_dragPreviewIndex = null;
});
}
​@override
Widget build(BuildContext context) {
final localizations = AppLocalizations.of(context)!;
final destinations = <_BottomNavDestination>[
_BottomNavDestination(
icon: Icons.home_outlined,
selectedIcon: Icons.home,
label: localizations.home,
),
_BottomNavDestination(
icon: Icons.search_outlined,
selectedIcon: Icons.search,
label: localizations.search,
),
_BottomNavDestination(
icon: Icons.explore_outlined,
selectedIcon: Icons.explore,
label: localizations.explore,
),
_BottomNavDestination(
icon: Icons.video_library_outlined,
selectedIcon: Icons.video_library,
label: localizations.library,
),
_BottomNavDestination(
icon: Icons.settings_outlined,
selectedIcon: Icons.settings,
label: localizations.settings,
),
];
​final theme = Theme.of(context);
final colorScheme = theme.colorScheme;
final isDark = theme.brightness == Brightness.dark;
final tabCount = destinations.length;
final activeIndex = (_dragPreviewIndex ?? widget.currentIndex).clamp(
0,
tabCount - 1,
);
​final tabs = <Widget>[
for (final (i, d) in destinations.indexed)
Expanded(
child: _NavTabCell(
destination: d,
isSelected: i == activeIndex,
onTap: () {
HapticFeedback.selectionClick();
widget.onTap(i);
},
),
),
];
​return LayoutBuilder(
builder: (context, constraints) {
final fullWidth = constraints.maxWidth.clamp(0.0, 420.0);
return Align(
alignment: Alignment.bottomCenter,
heightFactor: 1,
child: SizedBox(
width: fullWidth,
height: CustomBottomNavBar.height,
child: MatteGlassPill(
// Most of the theme's surface, not a tint: over the brightest
// and darkest posters the icons keep 3:1 (WCAG 1.4.11) - 7.4:1
// on the dark theme, 3.7:1 on the light - where a 22% glass
// left them at 1.1:1 and 1.8:1.
surfaceColor: colorScheme.surface.withValues(alpha: 0.8),
child: Material(
type: MaterialType.transparency,
child: LayoutBuilder(
builder: (context, innerConstraints) {
final innerWidth = innerConstraints.maxWidth;
final tabWidth = innerWidth / tabCount;
final isDragging = _dragOffset != null;
final maxLeft = math.max(0.0, innerWidth - tabWidth);
final indicatorLeft = isDragging
? (_dragOffset! - tabWidth / 2).clamp(0.0, maxLeft)
: activeIndex * tabWidth;
​return GestureDetector(
behavior: HitTestBehavior.translucent,
onHorizontalDragStart: (details) => _updateDrag(
details.localPosition.dx,
tabWidth,
tabCount,
),
onHorizontalDragUpdate: (details) => updateDrag(
details.localPosition.dx,
tabWidth,
tabCount,
),
onHorizontalDragEnd: () => _finishDrag(),
onHorizontalDragCancel: _cancelDrag,
child: Stack(
children: [
AnimatedPositioned(
duration: isDragging
? Duration.zero
: const Duration(milliseconds: 300),
curve: Curves.easeOutCubic,
left: indicatorLeft,
top: 2,
bottom: 2,
width: tabWidth,
child: IgnorePointer(
child: _SlidingGlassIndicator(
colorScheme: colorScheme,
isDark: isDark,
isDragging: isDragging,
),
),
),
Row(children: tabs),
],
),
);
},
),
),
),
),
);
},
);
}
}
​/// Tinted frosted-glass indicator pill that glides smoothly between active menu items.
class _SlidingGlassIndicator extends StatelessWidget {
final ColorScheme colorScheme;
final bool isDark;
final bool isDragging;
​const _SlidingGlassIndicator({
required this.colorScheme,
required this.isDark,
required this.isDragging,
});
​@override
Widget build(BuildContext context) {
final radius = BorderRadius.circular(26);
final specularTint =
Color.lerp(colorScheme.primary, Colors.white, isDark ? 0.35 : 0.55)!;
final rimTint =
Color.lerp(colorScheme.primary, Colors.white, isDark ? 0.45 : 0.65)!;
​final topAlpha = isDark
? (isDragging ? 0.44 : 0.34)
: (isDragging ? 0.48 : 0.36);
final midAlpha = isDark
? (isDragging ? 0.34 : 0.24)
: (isDragging ? 0.28 : 0.20);
final bottomAlpha = isDark
? (isDragging ? 0.24 : 0.16)
: (isDragging ? 0.22 : 0.14);
final borderAlpha = isDark
? (isDragging ? 0.55 : 0.40)
: (isDragging ? 0.65 : 0.50);
​return Padding(
padding: const EdgeInsets.symmetric(horizontal: 2),
child: ClipRRect(
borderRadius: radius,
child: BackdropFilter(
filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
child: DecoratedBox(
decoration: BoxDecoration(
borderRadius: radius,
gradient: LinearGradient(
begin: Alignment.topLeft,
end: Alignment.bottomRight,
colors: [
specularTint.withValues(alpha: topAlpha),
colorScheme.primary.withValues(alpha: midAlpha),
colorScheme.secondary.withValues(alpha: bottomAlpha),
],
stops: const [0.0, 0.52, 1.0],
),
border: Border.all(
color: rimTint.withValues(alpha: borderAlpha),
width: 1.1,
),
boxShadow: [
BoxShadow(
color: colorScheme.primary.withValues(
alpha: isDark
? (isDragging ? 0.36 : 0.26)
: (isDragging ? 0.24 : 0.16),
),
blurRadius: isDragging ? 16 : 12,
spreadRadius: -2,
offset: const Offset(0, 2),
),
],
),
),
),
),
);
}
}
​class _NavTabCell extends StatefulWidget {
final _BottomNavDestination destination;
final bool isSelected;
final VoidCallback onTap;
​const _NavTabCell({
required this.destination,
required this.isSelected,
required this.onTap,
});
​@override
State<_NavTabCell> createState() => _NavTabCellState();
}
​class _NavTabCellState extends State<_NavTabCell> {
bool _isFocused = false;
​@override
Widget build(BuildContext context) {
final colorScheme = Theme.of(context).colorScheme;
​return Semantics(
button: true,
selected: widget.isSelected,
label: widget.destination.label,
child: Tooltip(
message: widget.destination.label,
child: AnimatedContainer(
duration: AppFocus.duration,
// The ring, and not a colour: the selected tab is already in the
// accent, so focus there would otherwise show nothing at all. A
// neutral ring, and none of it on a phone being tapped.
decoration: BoxDecoration(
borderRadius: BorderRadius.circular(26),
border: AppFocus.border(
context,
focused: showFocusIndicator(context, _isFocused),
),
),
// The ink's own focus, so a tab is one stop for the keyboard.
child: InkWell(
borderRadius: BorderRadius.circular(26),
focusColor: Colors.transparent,
hoverColor: colorScheme.primary.withValues(alpha: 0.08),
splashFactory: NoSplash.splashFactory,
onFocusChange: (focused) => setState(() => _isFocused = focused),
onTap: widget.onTap,
child: Center(
child: AnimatedScale(
scale: widget.isSelected ? 1.08 : 1.0,
duration: const Duration(milliseconds: 220),
curve: Curves.easeOutCubic,
child: Icon(
widget.isSelected
? widget.destination.selectedIcon
: widget.destination.icon,
color: widget.isSelected
? colorScheme.primary
: colorScheme.onSurfaceVariant,
size: 24,
),
),
),
),
),
),
);
}
}
​class _BottomNavDestination {
final IconData icon;
final IconData selectedIcon;
final String label;
​const _BottomNavDestination({
required this.icon,
required this.selectedIcon,
required this.label,
});
}
