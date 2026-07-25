import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/AppRouteName.dart';
import '../features/authentication/presentation/pages/login_screen.dart';
import '../features/authentication/presentation/pages/sign_up_screen.dart';
import '../features/authentication/presentation/provider/auth_providers.dart';
import '../features/chatList/presentation/pages/chatlist_page.dart';
import '../features/message/presentation/pages/message_page.dart';
import '../features/userList/presentation/pages/add_user_group.dart';
import '../features/userList/presentation/pages/create_group_screen.dart';
import '../features/userList/presentation/pages/create_chat_screen.dart';
import 'go_router_refresh_stream.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(auth.authStateChanges()),
    redirect: (context, state) {
      final loggedIn = auth.currentUser != null;
      final loggingIn =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';

      // Not logged in and not already heading to login/signup → send to login
      if (!loggedIn && !loggingIn) return '/login';

      // Logged in but sitting on login/signup → send to home
      if (loggedIn && loggingIn) return '/';

      // No redirect needed
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: AppRouteName.home,
        builder: (context, state) => ChatList(),
      ),
      GoRoute(
        path: '/message/:chatId',
        name: AppRouteName.message,
        builder: (context, state) {
          final chatId = state.pathParameters['chatId']!;
          final extra = state.extra as Map<String, dynamic>;
          final chatName = extra['user'];
          final chatType = extra['type'];
          return MessagePage(chatId: chatId, chatName: chatName, chatType: chatType,);
        },
      ),
      GoRoute(
        path: '/addUserGroup',
        name: AppRouteName.addUserGroup,
        builder: (context, state) {
          final chatId = state.extra as String;
          return AddUserInGroup(chatId: chatId);
        },
      ),
      GoRoute(
        path: '/login',
        name: AppRouteName.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/users',
        name: AppRouteName.users,
        builder: (context, state) => const CreateChatScreen(),
      ),
      GoRoute(
        path: '/createGroup',
        name: AppRouteName.createGroup,
        builder: (context, state) => const CreateGroupScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: AppRouteName.signup,
        builder: (context, state) => const SignUpScreen(),
      ),
    ],
  );
});
