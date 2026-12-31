import 'package:budget_engine/budget_engine.dart';

import 'mappers.dart';
import 'snapshot.dart';

typedef _Json = Map<String, Object?>;

Map<String, Object?> snapshotToJson(BudgetSnapshot s) => {
  'movements': [for (final m in s.journal.movements) _movement(m)],
  'envelopes': [
    for (final e in s.envelopes) _envelope(e, false),
    for (final e in s.archivedEnvelopes) _envelope(e, true),
  ],
  'reserves': [
    for (final r in s.reserves) _reserve(r, false),
    for (final r in s.archivedReserves) _reserve(r, true),
  ],
  'projects': [for (final p in s.projects) _project(p)],
  'challenges': [for (final c in s.challenges) _challenge(c)],
  'refusedAdvice': s.refusedAdvice.map((key, day) => MapEntry(key, '$day')),
  'postponed': [
    for (final p in s.postponed)
      {
        'id': p.id,
        'name': p.name,
        'price': p.price,
        'envelopeId': p.envelopeId,
        'remindOn': '${p.remindOn}',
      },
  ],
  'usage': [
    for (final u in s.usage)
      {'kind': u.kind.name, 'on': '${u.on}', 'millis': u.millis},
  ],
  'media': [
    for (final m in s.media)
      {
        'id': m.id,
        'projectId': m.projectId,
        'kind': m.kind.name,
        'position': m.position,
      },
  ],
  'settings': {
    'startDay': s.settings.startDay,
    'closedThrough': s.settings.closedThrough?.toString(),
    'shownOn': s.settings.shownOn?.toString(),
    'reconciledOn': s.settings.reconciledOn?.toString(),
    'isLocked': s.settings.isLocked,
    'hidesAmounts': s.settings.hidesAmounts,
    'exportedOn': s.settings.exportedOn?.toString(),
    'backupLaterOn': s.settings.backupLaterOn?.toString(),
    'mainProjectId': s.settings.mainProjectId,
    'shown': switch (s.settings.shown) {
      null => null,
      final a => {
        'rule': a.rule.name,
        'target': a.targetId,
        'amount': a.amount,
      },
    },
  },
};

/// Checks everything, engine rules included. Throws [FormatException].
BudgetSnapshot snapshotFromJson(Map<String, Object?> json) {
  try {
    return _snapshot(json);
  } on FormatException {
    rethrow;
  } catch (e) {
    // Casts and engine checks throw errors: here they only mean bad input.
    throw FormatException('Invalid budget data (${e.runtimeType})');
  }
}

BudgetSnapshot _snapshot(_Json json) {
  final envelopes = _list(json, 'envelopes');
  final reserves = _list(json, 'reserves');
  final settings = json['settings'] as _Json;
  final shown = settings['shown'] as _Json?;
  final startDay = settings['startDay'] as int;
  if (startDay < 1 || startDay > 31) {
    throw const FormatException('Invalid first day of the month');
  }
  final snapshot = BudgetSnapshot(
    journal: Journal(_list(json, 'movements').map(_movementFrom)),
    envelopes: _where(envelopes, archived: false, _envelopeFrom),
    archivedEnvelopes: _where(envelopes, archived: true, _envelopeFrom),
    reserves: _where(reserves, archived: false, _reserveFrom),
    archivedReserves: _where(reserves, archived: true, _reserveFrom),
    projects: _list(json, 'projects').map(_projectFrom).toList(),
    challenges: _list(json, 'challenges').map(_challengeFrom).toList(),
    refusedAdvice: (json['refusedAdvice'] as _Json).map(
      (key, day) => MapEntry(key, Day.parse(day as String)),
    ),
    // Older backups lack the fields read with a default here and below.
    postponed: [
      if (json['postponed'] != null)
        for (final p in _list(json, 'postponed'))
          PostponedPurchase(
            id: p['id'] as String,
            name: p['name'] as String?,
            price: p['price'] as int,
            envelopeId: p['envelopeId'] as String,
            remindOn: Day.parse(p['remindOn'] as String),
          ),
    ],
    usage: [
      if (json['usage'] != null)
        for (final u in _list(json, 'usage'))
          UsageEvent(
            enumFrom(UsageKind.values, u['kind'] as String, 'usage'),
            Day.parse(u['on'] as String),
            millis: u['millis'] as int?,
          ),
    ],
    media: [
      if (json['media'] != null)
        for (final m in _list(json, 'media'))
          ProjectMedia(
            id: m['id'] as String,
            projectId: m['projectId'] as String,
            kind: enumFrom(MediaKind.values, m['kind'] as String, 'media'),
            position: m['position'] as int,
          ),
    ],
    settings: BudgetSettings(
      startDay: startDay,
      closedThrough: _dayOrNull(settings['closedThrough']),
      shownOn: _dayOrNull(settings['shownOn']),
      reconciledOn: _dayOrNull(settings['reconciledOn']),
      isLocked: settings['isLocked'] as bool? ?? false,
      hidesAmounts: settings['hidesAmounts'] as bool? ?? false,
      exportedOn: _dayOrNull(settings['exportedOn']),
      backupLaterOn: _dayOrNull(settings['backupLaterOn']),
      mainProjectId: settings['mainProjectId'] as String?,
      shown: shown == null
          ? null
          : Advice(
              enumFrom(AdviceRule.values, shown['rule'] as String, 'rule'),
              shown['target'] as String,
              shown['amount'] as int,
            ),
    ),
  );
  if (snapshot.activeProjects.length > maxActiveProjects) {
    throw const FormatException('Too many active projects');
  }
  _check(snapshot);
  return snapshot;
}

/// What the database would refuse, or what the app could not show.
void _check(BudgetSnapshot s) {
  if (s.challenges.where((c) => c.state == ChallengeState.active).length > 1) {
    throw const FormatException('Several active challenges');
  }
  final pockets = [
    Pocket.unallocated,
    for (final e in [...s.envelopes, ...s.archivedEnvelopes]) e.pocket,
    for (final r in [...s.reserves, ...s.archivedReserves]) r.pocket,
    for (final p in s.projects) p.pocket,
  ];
  final known = pockets.toSet();
  final challenges = [
    for (final c in s.challenges)
      (c.challenge.envelopeId, c.challenge.week.start),
  ];
  final postponed = [for (final p in s.postponed) p.id];
  final media = [for (final m in s.media) m.id];
  if (known.length != pockets.length ||
      challenges.toSet().length != challenges.length ||
      postponed.toSet().length != postponed.length ||
      media.toSet().length != media.length) {
    throw const FormatException('Duplicate id');
  }
  for (final m in s.media) {
    if (!known.contains(Pocket.project(m.projectId))) {
      throw const FormatException('Media of an unknown project');
    }
    if (s.mediaOf(m.projectId).length > maxProjectMedia) {
      throw const FormatException('Too many photos and videos');
    }
  }
  for (final m in s.journal.movements) {
    if (![m.from, m.to].nonNulls.every(known.contains)) {
      throw const FormatException('Movement of an unknown pocket');
    }
  }
}

Iterable<_Json> _list(_Json json, String key) =>
    (json[key] as List<Object?>).cast<_Json>();

List<T> _where<T>(
  Iterable<_Json> items,
  T Function(_Json) read, {
  required bool archived,
}) => [
  for (final item in items)
    if (item['archived'] as bool == archived) read(item),
];

Day? _dayOrNull(Object? text) =>
    text == null ? null : Day.parse(text as String);

_Json? _pocket(Pocket? p) =>
    p == null ? null : {'kind': p.kind.name, 'id': p.id};

Pocket? _pocketFrom(Object? json) {
  if (json == null) return null;
  final pocket = json as _Json;
  return pocketFrom(pocket['kind'] as String, pocket['id'] as String);
}

_Json _movement(Movement m) => {
  'id': m.id,
  'kind': m.kind.name,
  'date': '${m.date}',
  'amount': m.amount,
  'from': _pocket(m.from),
  'to': _pocket(m.to),
  'note': m.note,
  'fundsFrom': m.fundsFrom?.toString(),
  'isRepayment': m.isRepayment,
  'operationId': m.operationId,
};

Movement _movementFrom(_Json j) => Movement(
  id: j['id'] as String,
  kind: enumFrom(MovementKind.values, j['kind'] as String, 'kind'),
  date: Day.parse(j['date'] as String),
  amount: j['amount'] as int,
  from: _pocketFrom(j['from']),
  to: _pocketFrom(j['to']),
  note: j['note'] as String?,
  fundsFrom: _dayOrNull(j['fundsFrom']),
  isRepayment: j['isRepayment'] as bool,
  operationId: j['operationId'] as String,
);

_Json _funding(Funding f) {
  final (kind, value) = fundingColumns(f);
  return {'kind': kind, 'value': value};
}

Funding _fundingFrom(Object? json) {
  final funding = json as _Json;
  return fundingFrom(funding['kind'] as String, funding['value'] as int?);
}

_Json _envelope(Envelope e, bool archived) => {
  'id': e.id,
  'name': e.name,
  'position': e.position,
  'createdOn': '${e.createdOn}',
  'essential': e.essential,
  'period': e.period.name,
  'type': e.type.name,
  'leftover': e.leftover.name,
  'funding': _funding(e.funding),
  'archived': archived,
};

Envelope _envelopeFrom(_Json j) => Envelope(
  id: j['id'] as String,
  name: j['name'] as String,
  position: j['position'] as int,
  createdOn: Day.parse(j['createdOn'] as String),
  essential: j['essential'] as bool,
  period: enumFrom(EnvelopePeriod.values, j['period'] as String, 'period'),
  type: enumFrom(EnvelopeType.values, j['type'] as String, 'type'),
  leftover: enumFrom(Leftover.values, j['leftover'] as String, 'leftover'),
  funding: _fundingFrom(j['funding']),
);

_Json _reserve(Reserve r, bool archived) => {
  'id': r.id,
  'name': r.name,
  'target': r.target,
  'due': '${r.due}',
  'dueDay': r.dueDay,
  'repeat': r.repeat.name,
  'archived': archived,
};

Reserve _reserveFrom(_Json j) => Reserve(
  id: j['id'] as String,
  name: j['name'] as String,
  target: j['target'] as int,
  due: Day.parse(j['due'] as String),
  dueDay: j['dueDay'] as int?,
  repeat: enumFrom(Repeat.values, j['repeat'] as String, 'repeat'),
);

_Json _project(Project p) => {
  'id': p.id,
  'name': p.name,
  'target': p.target,
  'plannedMonthly': p.plannedMonthly,
  'createdOn': '${p.createdOn}',
  'resumedOn': p.resumedOn?.toString(),
  'deadline': p.deadline?.toString(),
  'status': p.status.name,
  'funding': _funding(p.funding),
  'milestones': [
    for (final m in p.milestones) {'name': m.name, 'amount': m.amount},
  ],
  'description': p.description,
  'suspensions': [
    for (final s in p.suspensions)
      {'start': '${s.start}', 'until': '${s.until}'},
  ],
};

Project _projectFrom(_Json j) => Project(
  id: j['id'] as String,
  name: j['name'] as String,
  target: j['target'] as int,
  plannedMonthly: j['plannedMonthly'] as int,
  createdOn: Day.parse(j['createdOn'] as String),
  resumedOn: _dayOrNull(j['resumedOn']),
  deadline: _dayOrNull(j['deadline']),
  status: enumFrom(ProjectStatus.values, j['status'] as String, 'status'),
  funding: _fundingFrom(j['funding']),
  milestones: [
    for (final m in _list(j, 'milestones'))
      Milestone(m['name'] as String, m['amount'] as int),
  ],
  description: j['description'] as String? ?? '',
  suspensions: [
    if (j['suspensions'] != null)
      for (final s in _list(j, 'suspensions'))
        Suspension(
          Day.parse(s['start'] as String),
          Day.parse(s['until'] as String),
        ),
  ],
);

_Json _challenge(StoredChallenge c) => {
  'envelopeId': c.challenge.envelopeId,
  'weekStart': '${c.challenge.week.start}',
  'weekEnd': '${c.challenge.week.end}',
  'reference': c.challenge.reference,
  'target': c.challenge.target,
  'state': c.state.name,
};

StoredChallenge _challengeFrom(_Json j) => StoredChallenge(
  Challenge(
    envelopeId: j['envelopeId'] as String,
    week: Period(
      Day.parse(j['weekStart'] as String),
      Day.parse(j['weekEnd'] as String),
    ),
    reference: j['reference'] as int,
    target: j['target'] as int,
  ),
  enumFrom(ChallengeState.values, j['state'] as String, 'state'),
);
