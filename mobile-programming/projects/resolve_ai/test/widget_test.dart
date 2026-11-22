import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:resolve_ai/src/core/app.dart';
import 'package:resolve_ai/src/data/services/local_storage_service.dart';

void main() {
  setUp(() async {
    await Hive.openBox(
      LocalStorageService.tableAccounts,
      bytes: Uint8List(0),
    );
    await Hive.openBox(
      LocalStorageService.tableSession,
      bytes: Uint8List(0),
    );
    await Hive.openBox(
      LocalStorageService.tableTickets,
      bytes: Uint8List(0),
    );
    await Hive.openBox(
      LocalStorageService.tableCategories,
      bytes: Uint8List(0),
    );
  });

  tearDown(() async {
    await Hive.close();
  });

  testWidgets('Starts on LoginScreen when local Hive database is empty', (
    tester,
  ) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('Resolve aí'), findsOneWidget);
    expect(find.text('Entrar na sua conta'), findsOneWidget);
    expect(find.text('Criar perfil'), findsOneWidget);
  });

  testWidgets(
    'Creates technician profile, opens ticket, updates status, and enforces requester role restrictions',
    (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      // Navigate to CreateProfileScreen
      await tester.tap(find.text('Criar perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Configure seu acesso'), findsOneWidget);

      // Fill profile form as technician
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Ricardo Alves');
      await tester.enterText(fields.at(1), 'ricardo@empresa.com');
      await tester.enterText(fields.at(2), '1234');
      await tester.ensureVisible(find.text('Técnico de manutenção'));
      await tester.tap(find.text('Técnico de manutenção'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Criar perfil'));
      await tester.pumpAndSettle();
      // Let the welcome SnackBar dismiss so bottom buttons are unobstructed.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Now on TicketListScreen (empty state)
      expect(find.text('Chamados'), findsWidgets);
      expect(find.text('Nenhum chamado aberto'), findsOneWidget);

      // Switch to NewTicketScreen tab via top button
      await tester.tap(find.widgetWithText(ElevatedButton, 'Abrir'));
      await tester.pumpAndSettle();

      // Fill new ticket form
      final ticketFields = find.byType(TextFormField);
      await tester.enterText(
        ticketFields.at(0),
        'Vazamento na tubulação do 3º andar',
      );
      await tester.tap(find.text('Hidráulica'));
      await tester.enterText(
        ticketFields.at(1),
        'Bloco B, Banheiro masculino',
      );
      await tester.tap(find.text('Alta'));
      await tester.enterText(
        ticketFields.at(2),
        'Vazamento constante sob a pia do banheiro masculino.',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Abrir chamado'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Back on TicketListScreen with 1 created ticket
      expect(find.text('Vazamento na tubulação do 3º andar'), findsOneWidget);
      expect(find.text('CHM-2001'), findsOneWidget);

      // Open TicketDetailsScreen as technician
      await tester.tap(find.text('Vazamento na tubulação do 3º andar'));
      await tester.pumpAndSettle();

      expect(find.text('Iniciar atendimento'), findsOneWidget);
      expect(find.text('Atribuir'), findsOneWidget);

      // Start service
      await tester.tap(find.text('Iniciar atendimento'));
      await tester.pumpAndSettle();

      expect(find.text('Concluir chamado'), findsOneWidget);
      expect(find.text('Alterar status'), findsOneWidget);

      // Go back to TicketListScreen
      await tester.tap(find.byTooltip('Voltar para chamados'));
      await tester.pumpAndSettle();
      expect(find.text('Em andamento'), findsWidgets);

      // Switch to Profile tab and change role to Solicitante
      await tester.tap(find.text('Perfil'));
      await tester.pumpAndSettle();
      expect(find.text('Ricardo Alves'), findsOneWidget);

      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Solicitante'));
      await tester.tap(find.text('Solicitante'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Salvar alterações'));
      await tester.tap(find.text('Salvar alterações'));
      await tester.pumpAndSettle();

      // Return to Chamados and open TicketDetailsScreen as Solicitante
      await tester.tap(find.text('Chamados'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vazamento na tubulação do 3º andar'));
      await tester.pumpAndSettle();

      // Technician actions must be hidden; view-only message shown
      expect(find.text('Concluir chamado'), findsNothing);
      expect(find.text('Alterar status'), findsNothing);
      expect(
        find.text(
          'Modo solicitante: apenas técnicos podem atualizar o atendimento.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Adds a custom category in NewTicketScreen, selects it, saves ticket, and persists it in Hive',
    (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      // Create requester profile
      await tester.tap(find.text('Criar perfil'));
      await tester.pumpAndSettle();

      final profileFields = find.byType(TextFormField);
      await tester.enterText(profileFields.at(0), 'Maria Oliveira');
      await tester.enterText(profileFields.at(1), 'maria@empresa.com');
      await tester.enterText(profileFields.at(2), '1234');
      await tester.ensureVisible(find.text('Solicitante'));
      await tester.tap(find.text('Solicitante'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Criar perfil'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Open NewTicketScreen
      await tester.tap(find.widgetWithText(ElevatedButton, 'Abrir'));
      await tester.pumpAndSettle();

      // Tap "+ Nova categoria"
      await tester.tap(find.text('Nova categoria'));
      await tester.pumpAndSettle();

      // Enter custom category name and confirm
      await tester.enterText(find.byType(TextField).last, 'Jardinagem');
      await tester.tap(find.text('Adicionar categoria'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Custom category pill is visible and auto-selected
      expect(find.text('Jardinagem'), findsOneWidget);

      // Submit ticket without tapping the category pill again (verifying auto-selection)
      final ticketFields = find.byType(TextFormField);
      await tester.enterText(ticketFields.at(0), 'Poda de árvore na entrada');
      await tester.enterText(ticketFields.at(1), 'Área externa, Portaria');
      await tester.tap(find.text('Média'));
      await tester.enterText(
        ticketFields.at(2),
        'Galhos bloqueando a passagem na calçada principal.',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(ElevatedButton, 'Abrir chamado'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Open created ticket details and verify custom category is saved
      await tester.tap(find.text('Poda de árvore na entrada'));
      await tester.pumpAndSettle();
      expect(find.text('Jardinagem'), findsOneWidget);

      // Return and open NewTicketScreen again — custom category still exists in Hive
      await tester.tap(find.byTooltip('Voltar para chamados'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Jardinagem'), findsOneWidget);
    },
  );
}
