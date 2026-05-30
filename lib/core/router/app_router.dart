import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/main/main_layout.dart';
import '../../features/auth/login_screen.dart';
import '../../features/business/business_dashboard_screen.dart';
import '../../models/app_user.dart';
import '../../features/auth/auth_gate.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey =
    GlobalKey<NavigatorState>();

final appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const AuthGate(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/main',
      builder: (context, state) => const MainLayout(),
    ),
    GoRoute(
      path: '/business',
      builder: (context, state) => const BusinessDashboardScreen(),
    ),
  ],
);
