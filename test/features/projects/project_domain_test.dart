import 'package:flutter_test/flutter_test.dart';
import 'package:task_flow/core/clock/logical_date.dart';
import 'package:task_flow/core/theme/themes/theme_helpers.dart';
import 'package:task_flow/features/projects/domain/project.dart';
import 'package:task_flow/features/projects/domain/project_groups.dart';

Project _project(
  String name, {
  ProjectType type = ProjectType.sequential,
  ProjectStatus status = ProjectStatus.active,
  LogicalDate? deadline,
}) => Project(
  id: name,
  name: name,
  sortKey: 'a0',
  createdAt: DateTime.utc(2026),
  updatedAt: DateTime.utc(2026),
  type: type,
  status: status,
  deadline: deadline,
);

void main() {
  group('enums', () {
    test('storage names round-trip', () {
      for (final type in ProjectType.values) {
        expect(ProjectType.fromStorage(type.storageName), type);
      }
      for (final status in ProjectStatus.values) {
        expect(ProjectStatus.fromStorage(status.storageName), status);
      }
      for (final pick in PoolPick.values) {
        expect(PoolPick.fromStorage(pick.storageName), pick);
      }
      expect(ProjectStatus.onHold.storageName, 'on_hold');
    });

    test('unknown stored text is an error, not a silent default', () {
      expect(() => ProjectType.fromStorage('x'), throwsFormatException);
      expect(() => ProjectStatus.fromStorage('x'), throwsFormatException);
      expect(() => PoolPick.fromStorage('x'), throwsFormatException);
    });
  });

  test('the palette size matches the theme palettes', () {
    expect(projectPaletteLight, hasLength(projectPaletteSize));
    expect(projectPaletteDark, hasLength(projectPaletteSize));
  });

  group('grouping (DESIGN §3.8, DNT-14)', () {
    test('status decides the group; pools and the archive stand apart', () {
      expect(groupOf(_project('a')), ProjectGroup.active);
      expect(
        groupOf(_project('a', status: ProjectStatus.onHold)),
        ProjectGroup.onHold,
      );
      expect(
        groupOf(_project('a', status: ProjectStatus.someday)),
        ProjectGroup.someday,
      );
      expect(groupOf(_project('a', type: ProjectType.pool)), ProjectGroup.pool);
      expect(
        groupOf(_project('a', status: ProjectStatus.archived)),
        ProjectGroup.archived,
      );
      expect(
        groupOf(
          _project('a', type: ProjectType.pool, status: ProjectStatus.archived),
        ),
        ProjectGroup.archived,
      );
    });

    test('groups keep the input order and skip empty ones', () {
      final groups = groupProjects([
        _project('a'),
        _project('b', status: ProjectStatus.archived),
        _project('c'),
        _project('d', type: ProjectType.pool),
      ]);
      expect(groups.keys, [
        ProjectGroup.active,
        ProjectGroup.pool,
        ProjectGroup.archived,
      ]);
      expect(groups[ProjectGroup.active]!.map((p) => p.name), ['a', 'c']);
      expect(groupProjects(const []), isEmpty);
    });
  });

  group('deadline', () {
    final today = LogicalDate(2026, 12, 1);

    test('days until the deadline; negative when overdue', () {
      expect(
        daysUntilDeadline(
          _project('a', deadline: LogicalDate(2026, 12, 15)),
          today,
        ),
        14,
      );
      expect(daysUntilDeadline(_project('a', deadline: today), today), 0);
      expect(
        daysUntilDeadline(
          _project('a', deadline: LogicalDate(2026, 11, 28)),
          today,
        ),
        -3,
      );
      expect(daysUntilDeadline(_project('a'), today), isNull);
    });
  });
}
