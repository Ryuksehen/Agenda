import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gestor_agenda/core/theme/app_theme.dart';
import 'package:gestor_agenda/features/planner/presentation/bloc/agenda_bloc.dart';
import 'package:gestor_agenda/features/planner/presentation/pages/agenda_page.dart';
import 'package:gestor_agenda/injection_container.dart' as di;
import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES');
  await di.init();
  runApp(const GestorAgendaApp());
}

/// Raíz de la app.
///
/// El [BlocProvider] va por encima del [MaterialApp] para que todas las rutas
/// (`AgendaPage` y `EventoFormPage`) compartan el mismo [AgendaBloc].
class GestorAgendaApp extends StatelessWidget {
  const GestorAgendaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AgendaBloc>(
      create: (_) => di.sl<AgendaBloc>()..add(const AgendaCargaSolicitada()),
      child: MaterialApp(
        title: 'Gestor de Agenda',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        locale: const Locale('es', 'ES'),
        supportedLocales: const <Locale>[Locale('es', 'ES')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const AgendaPage(),
      ),
    );
  }
}
