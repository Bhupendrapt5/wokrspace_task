import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'package:team_workspace/features/task/presentation/bloc/task_form_bloc.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_event.dart';
import 'package:team_workspace/features/task/presentation/bloc/task_form_state.dart';
import 'package:team_workspace/features/task/presentation/pages/task_form_page.dart';

class MockTaskFormBloc extends Mock implements TaskFormBloc {}

void main() {
  late MockTaskFormBloc mockTaskFormBloc;

  setUpAll(() {
    registerFallbackValue(const TaskFormEvent.submitted());
  });

  setUp(() {
    mockTaskFormBloc = MockTaskFormBloc();
    when(
      () => mockTaskFormBloc.state,
    ).thenReturn(const TaskFormState.initial());
    when(() => mockTaskFormBloc.stream).thenAnswer((_) => const Stream.empty());
  });

  Widget buildWidget() => MaterialApp(
    home: BlocProvider<TaskFormBloc>.value(
      value: mockTaskFormBloc,
      child: const TaskFormPage(),
    ),
  );

  testWidgets('renders all task form fields and submit button', (tester) async {
    await tester.pumpWidget(buildWidget());

    expect(find.text('Create New Task'), findsOneWidget);
    expect(find.text('Task Title *'), findsOneWidget);
    expect(find.text('Description *'), findsOneWidget);
    expect(find.text('Priority'), findsOneWidget);
    expect(find.text('Create Task'), findsOneWidget);
  });

  testWidgets(
    'entering text dispatches titleChanged and descriptionChanged events',
    (tester) async {
      await tester.pumpWidget(buildWidget());

      await tester.enterText(find.byType(TextField).at(0), 'Build Feature X');
      verify(
        () => mockTaskFormBloc.add(
          const TaskFormEvent.titleChanged('Build Feature X'),
        ),
      ).called(1);

      await tester.enterText(
        find.byType(TextField).at(1),
        'Detailed description',
      );
      verify(
        () => mockTaskFormBloc.add(
          const TaskFormEvent.descriptionChanged('Detailed description'),
        ),
      ).called(1);
    },
  );

  testWidgets('tapping Create Task button dispatches submitted event', (
    tester,
  ) async {
    await tester.pumpWidget(buildWidget());

    await tester.tap(find.text('Create Task'));
    await tester.pump();

    verify(
      () => mockTaskFormBloc.add(const TaskFormEvent.submitted()),
    ).called(1);
  });
}
