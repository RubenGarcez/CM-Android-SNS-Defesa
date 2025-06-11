import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prjectcm/screens/avaliacoes_page.dart';
import 'package:prjectcm/screens/lista_page.dart';
import 'package:prjectcm/screens/mini_dashboard_page.dart';

import 'dashboard_page.dart';
import 'mapa_page.dart';

final pages = [
  (title: 'Dashboard', icon: const Icon(Icons.dashboard_outlined), widget: Dashboard_page(), key: Key('dashboard-bottom-bar-item')),
  (title: 'Lista', icon: const Icon(Icons.list), widget: Lista_page(), key: Key('lista-bottom-bar-item')),
  (title: 'Mapa', icon: const Icon(Icons.map), widget: Mapa_page(), key: Key('mapa-bottom-bar-item')),
  (title: 'Avaliações', icon: const Icon(Icons.playlist_add), widget: Avaliacoes_page(), key: Key('avaliacoes-bottom-bar-item')),
  (title: 'MiniDash', icon: const Icon(Icons.dashboard_customize_rounded), widget: Mini_Dashboard_page(), key: Key('mini_dashboard'))
];