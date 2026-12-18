// ignore_for_file: non_constant_identifier_names

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:app_lints/src/require_safe_call_in_repository_lint.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(RequireSafeCallInRepositoryTest);
    defineReflectiveTests(RequireSafeCallInRepositoryTestFileTest);
  });
}

@reflectiveTest
class RequireSafeCallInRepositoryTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = RequireSafeCallInRepository();
    newPackage('fpdart').addFile('lib/fpdart.dart', r'''
      class TaskEither<L, R> {}
      class Either<L, R> {}
    ''');
    newPackage('domain').addFile('lib/src/entities/base/base_repository.dart', r'''
      import 'dart:async';
      import 'package:fpdart/fpdart.dart';

      abstract class BaseRepository<F> {
        TaskEither<F, T> safeCall<T>(Future<T> Function() action) => TaskEither<F, T>();
        Either<F, T> safeCallSync<T>(T Function() action) => Either<F, T>();
        Stream<Either<F, T>> safeStream<T>(Stream<T> source) => throw 0;
        F provideDefaultFailure(Object error, StackTrace stack);
      }

      abstract class RepositoryContract extends BaseRepository<String> {
        TaskEither<String, int> load();
        Either<String, int> loadSync();
        Stream<Either<String, int>> watch();
        String label();
      }
    ''');
    super.setUp();
  }

  Future<void> test_expressionBody_withMatchingWrappers_doesNotReport() async {
    await assertNoDiagnostics(
      _repositorySource(r'''
      TaskEither<String, int> load() => safeCall(() async => 1);
      Either<String, int> loadSync() => safeCallSync(() => 1);
      Stream<Either<String, int>> watch() => safeStream(Stream<int>.value(1));
    '''),
    );
  }

  Future<void> test_blockBody_withMatchingWrappers_doesNotReport() async {
    await assertNoDiagnostics(
      _repositorySource(r'''
      TaskEither<String, int> load() {
        return safeCall(() async => 1);
      }
      Either<String, int> loadSync() {
        return safeCallSync(() => 1);
      }
      Stream<Either<String, int>> watch() {
        return safeStream(Stream<int>.value(1));
      }
    '''),
    );
  }

  Future<void> test_missingWrapper_reports() async {
    final code = _source(r'''
      TaskEither<String, int> load() => TaskEither<String, int>();
    ''');
    await assertDiagnostics(code, [lint(code.indexOf('load()'), 'load'.length, correctionContains: 'safeCall')]);
  }

  Future<void> test_mismatchedWrapper_reportsExpectedWrapper() async {
    final code = _source(r'''
      TaskEither<String, int> load() => safeCallSync(() => 1) as TaskEither<String, int>;
    ''');
    await assertDiagnostics(code, [lint(code.indexOf('load()'), 'load'.length, correctionContains: 'safeCall')]);
  }

  Future<void> test_conditionalReturn_withUnsafePath_reports() async {
    final code = _source(r'''
      TaskEither<String, int> load() {
        if (DateTime.now().millisecondsSinceEpoch.isEven) {
          return safeCall(() async => 1);
        }
        return TaskEither<String, int>();
      }
    ''');
    await assertDiagnostics(code, [lint(code.indexOf('load()'), 'load'.length)]);
  }

  Future<void> test_ignoredWrapperCall_reports() async {
    final code = _source(r'''
      TaskEither<String, int> load() {
        safeCall(() async => 1);
        return TaskEither<String, int>();
      }
    ''');
    await assertDiagnostics(code, [lint(code.indexOf('load()'), 'load'.length)]);
  }

  Future<void> test_nestedClosureReturn_isIgnored() async {
    await assertNoDiagnostics(
      _source(r'''
      TaskEither<String, int> load() {
        final callback = () {
          return 1;
        };
        callback();
        return safeCall(() async => 1);
      }
    '''),
    );
  }

  Future<void> test_excludedMembers_doNotReport() async {
    await assertNoDiagnostics(r'''
      import 'package:domain/src/entities/base/base_repository.dart';
      import 'package:fpdart/fpdart.dart';

      abstract class AbstractRepository extends RepositoryContract {
        TaskEither<String, int> load();
      }

      class RepositoryImpl extends RepositoryContract {
        static TaskEither<String, int> utility() => TaskEither<String, int>();
        TaskEither<String, int> _helper() => TaskEither<String, int>();

        @override
        String provideDefaultFailure(Object error, StackTrace stack) => '';

        @override
        TaskEither<String, int> load() => safeCall(() async => 1);

        @override
        Either<String, int> loadSync() => safeCallSync(() => 1);

        @override
        Stream<Either<String, int>> watch() => safeStream(Stream<int>.value(1));

        @override
        String label() => 'repository';
      }
    ''');
  }

  Future<void> test_additionalPublicMethod_doesNotReport() async {
    await assertNoDiagnostics(
      _source(r'''
      TaskEither<String, int> extra() => TaskEither<String, int>();
      TaskEither<String, int> load() => safeCall(() async => 1);
    '''),
    );
  }

  Future<void> test_unrelatedClass_doesNotReport() async {
    await assertNoDiagnostics(r'''
      import 'package:fpdart/fpdart.dart';

      class RepositoryImpl {
        TaskEither<String, int> safeCall(TaskEither<String, int> value) => value;
        TaskEither<String, int> load() => safeCall(TaskEither<String, int>());
      }
    ''');
  }

  String _source(String members) => _repositorySource('''
        $members

        @override
        Either<String, int> loadSync() => safeCallSync(() => 1);

        @override
        Stream<Either<String, int>> watch() => safeStream(Stream<int>.value(1));
      ''');

  String _repositorySource(String members) =>
      '''
      import 'package:domain/src/entities/base/base_repository.dart';
      import 'package:fpdart/fpdart.dart';

      class RepositoryImpl extends RepositoryContract {
        @override
        String provideDefaultFailure(Object error, StackTrace stack) => '';

        $members

        @override
        String label() => 'repository';
      }
    ''';
}

@reflectiveTest
class RequireSafeCallInRepositoryTestFileTest extends AnalysisRuleTest {
  @override
  String get testFileName => 'repository_test.dart';

  @override
  void setUp() {
    rule = RequireSafeCallInRepository();
    newPackage('fpdart').addFile('lib/fpdart.dart', r'''
      class TaskEither<L, R> {}
      class Either<L, R> {}
    ''');
    newPackage('domain').addFile('lib/src/entities/base/base_repository.dart', r'''
      import 'package:fpdart/fpdart.dart';

      abstract class BaseRepository<F> {
        TaskEither<F, T> safeCall<T>(Future<T> Function() action) => TaskEither<F, T>();
        F provideDefaultFailure(Object error, StackTrace stack);
      }

      abstract class RepositoryContract extends BaseRepository<String> {
        TaskEither<String, int> load();
      }
    ''');
    super.setUp();
  }

  Future<void> test_unsafeRepositoryOverride_doesNotReport() async {
    await assertNoDiagnostics(r'''
      import 'package:domain/src/entities/base/base_repository.dart';
      import 'package:fpdart/fpdart.dart';

      class RepositoryStub extends RepositoryContract {
        @override
        String provideDefaultFailure(Object error, StackTrace stack) => '';

        @override
        TaskEither<String, int> load() => TaskEither<String, int>();
      }
    ''');
  }
}
