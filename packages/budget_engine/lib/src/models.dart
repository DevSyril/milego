import 'day.dart';
import 'journal.dart';

/// How a pocket is fed when income arrives.
sealed class Funding {
  const Funding();
}

final class NoFunding extends Funding {
  const NoFunding();
}

/// A fixed amount per budget month, or per week for a weekly envelope.
final class FixedFunding extends Funding {
  FixedFunding(this.amount) {
    _requirePositive(amount, 'amount');
  }
  final int amount;
}

/// A share of what is left after reserves and fixed amounts.
final class PercentFunding extends Funding {
  PercentFunding(this.percent) {
    if (percent < 1 || percent > 100) {
      throw ArgumentError.value(percent, 'percent', 'must be 1 to 100');
    }
  }
  final int percent;
}

enum EnvelopePeriod { month, week }

/// [singlePayment] envelopes, such as rent, have no daily pace.
enum EnvelopeType { daily, singlePayment }

/// What happens to the money left at the end of a period.
enum Leftover { carryOver, toProject, toUnallocated }

final class Envelope {
  Envelope({
    required this.id,
    required this.name,
    required this.position,
    required this.createdOn,
    this.essential = false,
    this.period = EnvelopePeriod.month,
    this.type = EnvelopeType.daily,
    this.leftover = Leftover.carryOver,
    Funding? funding,
  }) : funding = funding ?? const NoFunding();

  final String id;
  final String name;
  final int position;
  final Day createdOn;
  final bool essential;
  final EnvelopePeriod period;
  final EnvelopeType type;
  final Leftover leftover;
  final Funding funding;

  Pocket get pocket => Pocket.envelope(id);

  Period periodOf(Day d, int startDay) => switch (period) {
        EnvelopePeriod.month => budgetMonthOf(d, startDay),
        EnvelopePeriod.week => weekOf(d),
      };
}

enum Repeat { none, quarterly, yearly }

/// Money set aside for a dated expense.
final class Reserve {
  Reserve({
    required this.id,
    required this.name,
    required this.target,
    required this.due,
    int? dueDay,
    this.repeat = Repeat.none,
  }) : dueDay = dueDay ?? due.day {
    _requirePositive(target, 'target');
    if (this.dueDay < 1 || this.dueDay > 31) {
      throw ArgumentError.value(dueDay, 'dueDay', 'must be 1 to 31');
    }
  }

  final String id;
  final String name;
  final int target;
  final Day due;

  /// The wanted day of the month. [due] falls earlier in a shorter month.
  final int dueDay;
  final Repeat repeat;

  Pocket get pocket => Pocket.reserve(id);

  /// The same reserve at its next due date, or null when it does not repeat.
  Reserve? next() => _shifted(1);

  /// The same reserve at its previous due date: undoes [next].
  Reserve? previous() => _shifted(-1);

  Reserve? _shifted(int times) {
    final months = switch (repeat) {
      Repeat.none => null,
      Repeat.quarterly => 3,
      Repeat.yearly => 12,
    };
    if (months == null) return null;
    final month = Day(due.year, due.month, 1).addMonths(months * times);
    final last = month.addMonths(1).addDays(-1);
    return Reserve(
        id: id,
        name: name,
        target: target,
        due: dueDay < last.day ? month.addDays(dueDay - 1) : last,
        dueDay: dueDay,
        repeat: repeat);
  }
}

enum ProjectStatus { active, paused, completed, archived }

final class Milestone {
  Milestone(this.name, this.amount) {
    _requirePositive(amount, 'amount');
  }
  final String name;
  final int amount;
}

final class Project {
  Project({
    required this.id,
    required this.name,
    required this.target,
    required this.plannedMonthly,
    required this.createdOn,
    this.resumedOn,
    this.status = ProjectStatus.active,
    List<Milestone> milestones = const [],
    Funding? funding,
  })  : milestones = List.unmodifiable(milestones),
        funding = funding ?? const NoFunding() {
    _requirePositive(target, 'target');
    if (plannedMonthly < 0) {
      throw ArgumentError.value(
          plannedMonthly, 'plannedMonthly', 'must not be negative');
    }
    if (milestones.length > 5) {
      throw ArgumentError('A project has at most 5 milestones');
    }
  }

  final String id;
  final String name;
  final int target;
  final int plannedMonthly;
  final Day createdOn;

  /// Last time the project started again after a pause.
  final Day? resumedOn;
  final ProjectStatus status;
  final List<Milestone> milestones;
  final Funding funding;

  Pocket get pocket => Pocket.project(id);
  bool get isActive => status == ProjectStatus.active;

  /// The pace is measured from here.
  Day get activeSince => resumedOn ?? createdOn;

  Project copyWith({
    String? name,
    int? target,
    int? plannedMonthly,
    Day? resumedOn,
    ProjectStatus? status,
    List<Milestone>? milestones,
    Funding? funding,
  }) =>
      Project(
          id: id,
          name: name ?? this.name,
          target: target ?? this.target,
          plannedMonthly: plannedMonthly ?? this.plannedMonthly,
          createdOn: createdOn,
          resumedOn: resumedOn ?? this.resumedOn,
          status: status ?? this.status,
          milestones: milestones ?? this.milestones,
          funding: funding ?? this.funding);
}

/// Suggested spending per day, given what is available for the period, until the end of the period, rounded down to
/// the hundred. Null for single payment envelopes, 0 for a negative balance.
int? dailyPace(Envelope e, int balance, Day today, int startDay) {
  if (e.type == EnvelopeType.singlePayment) return null;
  if (balance <= 0) return 0;
  final daysLeft = e.periodOf(today, startDay).daysLeft(today);
  return balance ~/ daysLeft ~/ 100 * 100;
}

void _requirePositive(int value, String name) {
  if (value <= 0) throw ArgumentError.value(value, name, 'must be positive');
}
