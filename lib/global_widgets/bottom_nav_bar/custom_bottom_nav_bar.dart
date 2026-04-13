import 'package:chattik/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import '../../app_data/resources/resource.dart';

class CustomBottomNavBar extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  State<CustomBottomNavBar> createState() => _CustomBottomNavBarState();
}

class _CustomBottomNavBarState extends State<CustomBottomNavBar> {
  void _onFabTap() {
    widget.onItemTapped(2);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final bool isFabSelected = widget.selectedIndex == 2;

    return Stack(
      alignment: Alignment.bottomCenter,
      clipBehavior: Clip.none,
      children: [
        // Main Clipped Navigation Bar
        ClipPath(
          clipper: CustomNavBarClipper(),
          child: Container(
            height: 80,
            color: colorScheme.surface,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(
                    iconSize: 22,
                    textTheme: textTheme,
                    icon: R.images.homeIcon,
                    label: AppLocalizations.of(context)!.home,
                    index: 0,
                    colorScheme: colorScheme),
                _buildNavItem(
                    iconSize: 23,
                    textTheme: textTheme,
                    icon: R.images.contestIcon,
                    label: AppLocalizations.of(context)!.contest,
                    index: 1,
                    colorScheme: colorScheme),
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(AppLocalizations.of(context)!.chats,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: isFabSelected
                                ? colorScheme.primary
                                : colorScheme.tertiaryFixed,
                          ))),
                ), // Space for FAB
                _buildNavItem(
                    iconSize: 21,
                    textTheme: textTheme,
                    icon: R.images.callIcon,
                    label: AppLocalizations.of(context)!.calls,
                    index: 3,
                    colorScheme: colorScheme),
                _buildNavItem(
                    iconSize: 23,
                    textTheme: textTheme,
                    icon: R.images.profileIcon,
                    label: AppLocalizations.of(context)!.account,
                    index: 4,
                    colorScheme: colorScheme),
              ],
            ),
          ),
        ),

        // Outlined Layer (Placed on TOP)
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              size: Size(MediaQuery.of(context).size.width, 80),
              painter: NavBarOutlinePainter(colorScheme.primary),
            ),
          ),
        ),

        // Floating Action Button (FAB) with Persistent Selected State
        Positioned(
          bottom: 40, // Adjusted for larger FAB
          child: GestureDetector(
            onTap: _onFabTap,
            child: Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: colorScheme.primary,
                  width: isFabSelected ? 3.0 : 1,
                ),
              ),
              child: FloatingActionButton(
                backgroundColor: colorScheme.surface,
                elevation: 0,
                shape: CircleBorder(),
                onPressed: _onFabTap,
                child: ImageIcon(
                  AssetImage(R.images.chatIcon),
                  color: isFabSelected
                      ? colorScheme.primary
                      : colorScheme.tertiaryFixed,
                  size: 30, // Slightly increased icon size
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavItem(
      {required TextTheme textTheme,
      required double iconSize,
      required String icon,
      required String label,
      required int index,
      required ColorScheme colorScheme}) {
    final bool isSelected = index == widget.selectedIndex;
    return InkWell(
      onTap: () => widget.onItemTapped(index),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            margin: EdgeInsets.only(top: 1),
            height: 4,
            width: 30,
            decoration: BoxDecoration(
              color: isSelected ? colorScheme.primary : Colors.transparent,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(2),
                bottomRight: Radius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                ImageIcon(
                  AssetImage(icon),
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.tertiaryFixed,
                  size: iconSize,
                ),
                SizedBox(height: 4),
                Text(label,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.tertiaryFixed,
                    )),
              ],
            ),
          )
        ],
      ),
    );
  }
}

// Clipper for NavBar with FAB Cutout
class CustomNavBarClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();

    double cutoutRadius = 35; // Increased for larger FAB
    double curveWidth = 110; // Slightly wider curve
    double centerX = size.width / 2;
    double curveDepth = 8; // Deeper curve for smoother transition

    path.lineTo(centerX - (curveWidth / 2), 0);

    // Smooth transition into the curve
    path.quadraticBezierTo(
      centerX - curveWidth / 2 + 14,
      curveDepth - 8,
      centerX - cutoutRadius - 6,
      curveDepth - 2,
    );

    // Smooth Circular FAB Cutout
    path.arcToPoint(
      Offset(centerX + cutoutRadius + 6, curveDepth - 2),
      radius: Radius.circular(cutoutRadius + 6),
      clockwise: false,
    );

    // Smooth exit from the cutout
    path.quadraticBezierTo(
      centerX + curveWidth / 2 - 14,
      curveDepth - 8,
      centerX + (curveWidth / 2),
      0,
    );

    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => true;
}

// Painter for NavBar Outline
class NavBarOutlinePainter extends CustomPainter {
  final Color borderColor;

  NavBarOutlinePainter(this.borderColor);

  @override
  void paint(Canvas canvas, Size size) {
    Path outlinePath = CustomNavBarClipper().getClip(size);

    Paint paint = Paint()
      ..color = Colors.transparent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5 // Slightly thicker outline
      ..strokeJoin = StrokeJoin.round
      ..color = borderColor;

    // Offset the path slightly outward to prevent overlap
    Path adjustedPath = outlinePath.shift(Offset(0, 1.5));

    canvas.drawPath(adjustedPath, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
