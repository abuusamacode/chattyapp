import 'package:chattik/app_data/lifecycle/user_activity_lifecycle_manager.dart';
import 'package:chattik/global_widgets/bottom_nav_bar/custom_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../drawer/build_drawer.dart';
import 'calls/calls_screen.dart';
import 'account/manage_account_screen.dart';
import 'chats/conversations/conversation_screen.dart';
import 'contest/contest_screen.dart';
import 'home/home_screen.dart';

class MainScreensHandler extends ConsumerStatefulWidget {
  final int? initialIndex;

  const MainScreensHandler({super.key, this.initialIndex});

  @override
  ConsumerState<MainScreensHandler> createState() => MainScreensHandlerState();
}

class MainScreensHandlerState extends ConsumerState<MainScreensHandler> {
  late int selectedIndex;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();
  late PageController _pageController;
  late List<Widget> pages;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex ?? 0;
    _pageController = PageController(initialPage: selectedIndex);

    // Initialize the pages list here where _scaffoldKey is accessible
    pages = [
      HomeScreen(
        onTapDrawer: () {
          _scaffoldKey.currentState?.openDrawer();
        },
      ),
      ContestScreen(),
      ConversationScreen(),
      CallsScreen(),
      ManageAccountScreen(),
    ];
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UserActivityLifecycleManager(
      child: Scaffold(
        key: _scaffoldKey,
        drawer: BuildDrawer(),
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          children: pages,
        ),
        bottomNavigationBar: CustomBottomNavBar(
          selectedIndex: selectedIndex,
          onItemTapped: (index) {
            _pageController.jumpToPage(
              index,
            );
          },
        ),
      ),
    );
  }
}
