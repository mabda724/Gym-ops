import 'package:flutter/material.dart';

const String appName = 'FitnessCenter';
const String appVersion = '1.48';
const String currencySymbol = 'G\$';
const String currencyCode = 'GYD';

const List<String> branches = [
  'Downtown HQ',
  'Westside Club',
  'Northgate Arena',
  'Harbor Point',
];

const List<Map<String, String>> navItems = [
  {'label': 'Dashboard', 'key': 'dashboard'},
  {'label': 'Members', 'key': 'members'},
  {'label': 'Subscriptions', 'key': 'subscriptions'},
  {'label': 'Coaches', 'key': 'coaches'},
  {'label': 'Schedule', 'key': 'schedule'},
  {'label': 'Purchases', 'key': 'purchases'},
  {'label': 'POS', 'key': 'pos'},
  {'label': 'Sessions', 'key': 'sessions'},
  {'label': 'Branches', 'key': 'branches'},
  {'label': 'Analytics', 'key': 'analytics'},
  {'label': 'AI Insights', 'key': 'insights'},
  {'label': 'Users', 'key': 'users'},
  {'label': 'Permissions', 'key': 'permissions'},
  {'label': 'License', 'key': 'licensing'},
  {'label': 'Access Control', 'key': 'access'},
  {'label': 'Security', 'key': 'security'},
  {'label': 'Email Reports', 'key': 'email'},
];

const Map<String, List<String>> navSections = {
  'COMMAND': ['dashboard', 'members', 'subscriptions'],
  'TRAINING': ['coaches', 'schedule', 'purchases', 'pos', 'sessions'],
  'INTEL': ['analytics', 'insights'],
  'SYSTEM': ['users', 'permissions', 'branches', 'licensing', 'access', 'security', 'email'],
};

const Set<String> adminNavKeys = {'licensing', 'access', 'email', 'users'};
