import 'dart:convert';
import 'dart:io';

import 'package:entity_catalog/entity_catalog.dart';
import 'package:test/test.dart';

final String _cid = GenesisWire.v10.catalogId;

Map<String, Object?> _create(
  String id, {
  Object? catalog,
  Object? sdm = false,
}) => <String, Object?>{
  'version': '1.0',
  'createSurface': <String, Object?>{
    'surfaceId': id,
    'catalogId': catalog ?? _cid,
    'sendDataModel': ?sdm,
  },
};

Map<String, Object?> _components(String id, List<Object?> components) =>
    <String, Object?>{
      'version': '1.0',
      'updateComponents': <String, Object?>{
        'surfaceId': id,
        'components': components,
      },
    };

Map<String, Object?> _kpi([String cid = 'root', String path = '/kpi']) =>
    <String, Object?>{
      'id': cid,
      'component': 'KeyIndicator',
      'data': <String, Object?>{'@path': path},
    };

Map<String, Object?> _data(String id, {Object? path = '/kpi'}) =>
    <String, Object?>{
      'version': '1.0',
      'updateDataModel': <String, Object?>{
        'surfaceId': id,
        'path': ?path,
        'value': <String, Object?>{'label': 'x'},
      },
    };

Map<String, Object?> _delete(String id) => <String, Object?>{
  'version': '1.0',
  'deleteSurface': <String, Object?>{'surfaceId': id},
};

String? _code(ValidatedEnvelope e) => switch (e.verdict) {
  ValidationRejected(:final code) => code,
  _ => null,
};

void main() {
  late GenesisMessageValidator v;
  setUp(() => v = GenesisMessageValidator(wire: GenesisWire.v10));

  ValidatedEnvelope open(String id) {
    final e = v.check(_create(id));
    expect(e.verdict, const ValidationAccepted());
    return e;
  }

  group('codes stateless', () {
    final cases = <String, (Map<String, Object?> Function(), String)>{
      'bad_version': (
        () => {..._create('a'), 'version': 'v0.8'},
        'bad_version',
      ),
      'aucune opération': (
        () => <String, Object?>{'version': '1.0'},
        'bad_operation',
      ),
      'opération inconnue': (
        () => <String, Object?>{'version': '1.0', 'foo': <String, Object?>{}},
        'bad_operation',
      ),
      'deux opérations': (
        () => {
          ..._create('a'),
          'deleteSurface': <String, Object?>{'surfaceId': 'a'},
        },
        'bad_operation',
      ),
      'corps non objet': (
        () => <String, Object?>{'version': '1.0', 'createSurface': 3},
        'bad_operation',
      ),
      'surfaceId invalide': (() => _create('a b'), 'bad_surface_id'),
      'surfaceId trop long': (() => _create('a' * 65), 'bad_surface_id'),
      'catalogId': (() => _create('a', catalog: 'x'), 'bad_catalog'),
      'sendDataModel non booléen': (
        () => _create('a', sdm: 'oui'),
        'bad_operation',
      ),
      'zéro composant': (() => _components('a', []), 'bad_component_count'),
      '101 composants': (
        () => _components('a', [for (var i = 0; i < 101; i++) _kpi('c$i')]),
        'bad_component_count',
      ),
      'composant non objet': (() => _components('a', ['x']), 'bad_component'),
      'id manquant': (
        () => _components('a', [
          <String, Object?>{'component': 'KeyIndicator'},
        ]),
        'bad_component',
      ),
      'id dupliqué': (
        () => _components('a', [_kpi('x'), _kpi('x')]),
        'duplicate_component_id',
      ),
      'composant hors liste': (
        () => _components('a', [
          {'id': 'root', 'component': 'Text'},
        ]),
        'component_not_allowed',
      ),
      'propriété inconnue': (
        () => _components('a', [
          {..._kpi(), 'style': 1},
        ]),
        'bad_property',
      ),
      'data littéral': (
        () => _components('a', [
          {..._kpi(), 'data': '99'},
        ]),
        'bad_property',
      ),
      'data avec deux clés': (
        () => _components('a', [
          {
            ..._kpi(),
            'data': {'@path': '/kpi', 'x': 1},
          },
        ]),
        'bad_property',
      ),
      'liaison sans barre': (
        () => _components('a', [_kpi('root', 'kpi')]),
        'bad_property',
      ),
      'liaison vide': (
        () => _components('a', [_kpi('root', '')]),
        'bad_property',
      ),
      'liaison > 128': (
        () => _components('a', [_kpi('root', '/${'a' * 128}')]),
        'bad_property',
      ),
      'liaison avec contrôle': (
        () => _components('a', [_kpi('root', '/k\u0007')]),
        'bad_property',
      ),
      'liaison tilde': (
        () => _components('a', [_kpi('root', '/k~2')]),
        'bad_property',
      ),
      'child hors liste blanche (bad_property avant bad_children, comme le Go)':
          (
            () => _components('a', [
              {..._kpi(), 'child': 3},
            ]),
            'bad_property',
          ),
      'children hors liste blanche': (
        () => _components('a', [
          {..._kpi(), 'children': 'x'},
        ]),
        'bad_property',
      ),
      'pointeur sans barre': (() => _data('a', path: 'kpi'), 'bad_pointer'),
      'pointeur non chaîne': (() => _data('a', path: 3), 'bad_pointer'),
      'pointeur tilde final': (() => _data('a', path: '/a~'), 'bad_pointer'),
      'version v0.9 sous le fil 1.0': (
        () => {..._create('a'), 'version': 'v0.9'},
        'bad_version',
      ),
      'liaison v0.9 {path} sous le fil 1.0 (littéral)': (
        () => _components('a', [
          {
            ..._kpi(),
            'data': {'path': '/kpi'},
          },
        ]),
        'bad_property',
      ),
      'liaison avec @path et path': (
        () => _components('a', [
          {
            ..._kpi(),
            'data': {'@path': '/kpi', 'path': '/kpi'},
          },
        ]),
        'bad_property',
      ),
      'createSurface avec components': (
        () => _create('a')
          ..update(
            'createSurface',
            (b) => {
              ...b! as Map<String, Object?>,
              'components': [_kpi()],
            },
          ),
        'bad_operation',
      ),
      'createSurface avec dataModel': (
        () => _create('a')
          ..update(
            'createSurface',
            (b) => {
              ...b! as Map<String, Object?>,
              'dataModel': <String, Object?>{'kpi': <String, Object?>{}},
            },
          ),
        'bad_operation',
      ),
      'createSurface avec metadata': (
        () => _create('a')
          ..update(
            'createSurface',
            (b) => {
              ...b! as Map<String, Object?>,
              'metadata': <String, Object?>{},
            },
          ),
        'bad_operation',
      ),
      'createSurface sans catalogId': (
        () => _create('a')
          ..update(
            'createSurface',
            (b) => {...b! as Map<String, Object?>}..remove('catalogId'),
          ),
        'bad_catalog',
      ),
      'updateComponents avec une clé de plus': (
        () => _components('a', [_kpi()])
          ..update(
            'updateComponents',
            (b) => {...b! as Map<String, Object?>, 'extra': 1},
          ),
        'bad_operation',
      ),
      'updateDataModel sans value': (
        () => _data('a')
          ..update(
            'updateDataModel',
            (b) => {...b! as Map<String, Object?>}..remove('value'),
          ),
        'bad_operation',
      ),
      'updateDataModel avec une clé de plus': (
        () => _data('a')
          ..update(
            'updateDataModel',
            (b) => {...b! as Map<String, Object?>, 'extra': 1},
          ),
        'bad_operation',
      ),
      'deleteSurface avec une clé de plus': (
        () => _delete('a')
          ..update(
            'deleteSurface',
            (b) => {...b! as Map<String, Object?>, 'extra': 1},
          ),
        'bad_operation',
      ),
      'callRendererFunction': (
        () => <String, Object?>{
          'version': '1.0',
          'callRendererFunction': <String, Object?>{
            'surfaceId': 'a',
            'functionCallId': 'f1',
            'callFunction': <String, Object?>{'@call': 'openUrl'},
          },
        },
        'bad_operation',
      ),
      for (final key in [
        '@catalogId',
        '@accessibility',
        '@checks',
        '@metadata',
      ])
        'composant avec $key': (
          () => _components('a', [
            {..._kpi(), key: <String, Object?>{}},
          ]),
          'bad_property',
        ),
      'trop profond': (
        () {
          Object? n = 'x';
          for (var i = 0; i < 20; i++) {
            n = <String, Object?>{'a': n};
          }
          return {..._create('a'), 'extra': n};
        },
        'too_deep',
      ),
      'trop gros': (
        () => _data('a', path: '/kpi')..['pad'] = 'x' * (64 * 1024),
        'too_large',
      ),
    };
    cases.forEach((name, c) {
      test(name, () {
        // Surface active : un refus la compense, mais le code reste celui-ci.
        v.check(_create('a'));
        expect(_code(v.check(c.$1())), c.$2);
      });
    });

    test('too_large compte les octets UTF-8, pas les caractères', () {
      // 25 000 × « é » = 50 000 caractères mais 50 000 octets ; 40 000 × « € »
      // = 40 000 caractères mais 120 000 octets.
      v.check(_create('a'));
      expect(_code(v.check(_data('a')..['pad'] = '€' * 40000)), 'too_large');
    });

    test('theme de createSurface refusé : clés du corps fermées (P1)', () {
      final m = _create('a');
      (m['createSurface']! as Map<String, Object?>)['theme'] = {'x': 1};
      expect(_code(v.check(m)), 'bad_operation');
    });

    test('sendDataModel absent toléré, path absent toléré', () {
      expect(
        v.check(_create('a', sdm: null)).verdict,
        const ValidationAccepted(),
      );
      expect(
        v.check(_data('a', path: null)).verdict,
        const ValidationAccepted(),
      );
      expect(v.check(_data('a', path: '')).verdict, const ValidationAccepted());
    });

    group('chemins d écriture (R4)', () {
      Map<String, Object?> write(String surface, Object? path, Object? value) =>
          <String, Object?>{
            'version': '1.0',
            'updateDataModel': <String, Object?>{
              'surfaceId': surface,
              'path': ?path,
              'value': value,
            },
          };

      GenesisMessageValidator strict([Map<String, String>? sub]) {
        final s = GenesisMessageValidator(
          wire: GenesisWire.v10,
          writableSubPaths: sub ?? GenesisContract.writableSubPaths,
        );
        expect(
          s.check(_create('checklist')).verdict,
          const ValidationAccepted(),
        );
        return s;
      }

      test('objet entier et sous-chemin déclaré (chaîne) acceptés', () {
        final s = strict();
        expect(
          s
              .check(write('checklist', '/checklist', <String, Object?>{}))
              .verdict,
          const ValidationAccepted(),
        );
        expect(
          s
              .check(write('checklist', '/checklist/decisionStatus', 'Bloquée'))
              .verdict,
          const ValidationAccepted(),
        );
      });

      test('tout autre chemin ou type est refusé path_not_allowed', () {
        final cases = <String, Map<String, Object?>>{
          'autre sous-chemin': write(
            'checklist',
            '/checklist/recommendation/level',
            'ok',
          ),
          'sous-chemin d une autre surface': write(
            'checklist',
            '/kpi/label',
            'x',
          ),
          'racine d une autre surface': write('checklist', '/kpi', {}),
          'type non chaîne': write('checklist', '/checklist/decisionStatus', 3),
          'chemin vide': write('checklist', '', {}),
          'racine /': write('checklist', '/', {}),
          'chemin absent': write('checklist', null, {}),
        };
        cases.forEach((name, msg) {
          expect(_code(strict().check(msg)), 'path_not_allowed', reason: name);
        });
      });

      test('pointeur invalide reste bad_pointer', () {
        expect(
          _code(strict().check(write('checklist', 'checklist', {}))),
          'bad_pointer',
        );
      });

      test('liste vide : seul l objet entier est admis', () {
        final s = strict(const <String, String>{});
        expect(
          s.check(write('checklist', '/checklist', {})).verdict,
          const ValidationAccepted(),
        );
        expect(
          _code(s.check(write('checklist', '/checklist/decisionStatus', 'x'))),
          'path_not_allowed',
        );
      });
    });

    test('catalogId attendu : celui de la GenesisWire', () {
      final other = GenesisMessageValidator(
        wire: const GenesisWire(
          version: '1.0',
          catalogId: 'urn:x',
          bindingKey: '@path',
        ),
      );
      expect(_code(other.check(_create('a'))), 'bad_catalog');
      expect(
        other.check(_create('a', catalog: 'urn:x')).verdict,
        const ValidationAccepted(),
      );
    });
  });

  group('fil hérité v0.9 (journaux enregistrés)', () {
    late GenesisMessageValidator legacy;
    setUp(
      () => legacy = GenesisMessageValidator(
        wire: GenesisWire.legacyV09,
        writableSubPaths: GenesisContract.writableSubPaths,
      ),
    );

    Map<String, Object?> v09(Map<String, Object?> m) => {
      ...m,
      'version': 'v0.9',
    };
    Map<String, Object?> create09() =>
        v09(_create('kpi', catalog: GenesisContract.legacyCatalogId));

    test('les exemples v1 (v0.9, liaison path) sont acceptés', () {
      for (final f in [
        'act1-kpi.jsonl',
        'act1-trend.jsonl',
        'act1-reviews.jsonl',
        'act1-checklist.jsonl',
      ]) {
        final text = File('${_contractsDir('v1').path}/examples/$f')
            .readAsStringSync()
            .replaceAll(r'${CATALOG_ID}', GenesisContract.legacyCatalogId);
        for (final l in const LineSplitter().convert(text)) {
          if (l.trim().isEmpty) continue;
          final m = Map<String, Object?>.from(jsonDecode(l) as Map);
          expect(
            legacy.check(m).verdict,
            const ValidationAccepted(),
            reason: f,
          );
        }
      }
      expect(legacy.activeSurfaces, {'kpi', 'trend', 'reviews', 'checklist'});
    });

    test('version 1.0 refusée : bad_version', () {
      expect(
        _code(
          legacy.check(
            _create('kpi', catalog: GenesisContract.legacyCatalogId),
          ),
        ),
        'bad_version',
      );
    });

    test('catalogue v2 refusé : bad_catalog', () {
      expect(_code(legacy.check(v09(_create('kpi')))), 'bad_catalog');
    });

    test('liaison @path refusée : bad_property', () {
      expect(legacy.check(create09()).verdict, const ValidationAccepted());
      expect(
        _code(legacy.check(v09(_components('kpi', [_kpi()])))),
        'bad_property',
      );
    });

    test('clés du corps fermées aussi : theme refusé bad_operation', () {
      final m = create09();
      (m['createSurface']! as Map<String, Object?>)['theme'] = {'x': 1};
      expect(_code(legacy.check(m)), 'bad_operation');
    });
  });

  group('état', () {
    test('surface inconnue', () {
      expect(_code(v.check(_components('ghost', [_kpi()]))), 'unknown_surface');
      expect(_code(v.check(_data('ghost'))), 'unknown_surface');
    });

    test('surface_exists', () {
      open('a');
      expect(_code(v.check(_create('a'))), 'surface_exists');
    });

    test(
      'createSurface en double : refusé sans compensation, surface gardée',
      () {
        open('a');
        final e = v.check(_create('a'));
        expect(_code(e), 'surface_exists');
        expect(e.compensations, isEmpty);
        expect(v.activeSurfaces, {'a'});
        expect(v.blockedSurfaces, isEmpty);
        expect(v.check(_data('a')).verdict, const ValidationAccepted());
        expect(
          v.check(_components('a', [_kpi()])).verdict,
          const ValidationAccepted(),
        );
      },
    );

    test('6 surfaces puis la 7e refusée sans compensation', () {
      for (var i = 0; i < 6; i++) {
        open('s$i');
      }
      final e = v.check(_create('s6'));
      expect(_code(e), 'surface_limit');
      expect(e.compensations, isEmpty);
      expect(v.activeSurfaces, hasLength(6));
    });

    test('plafond de 200 composants par surface (component_cap)', () {
      open('a');
      // Chaque lot porte `root` (pdr-0102) ; `root` ne compte qu'une fois.
      for (var b = 0; b < 2; b++) {
        expect(
          v
              .check(
                _components('a', [
                  _kpi('root'),
                  for (var i = 0; i < 99; i++) _kpi('c$b-$i'),
                ]),
              )
              .verdict,
          const ValidationAccepted(),
        );
      }
      // 199 composants : un de plus atteint exactement 200, accepté.
      expect(
        v.check(_components('a', [_kpi('root'), _kpi('c2')])).verdict,
        const ValidationAccepted(),
      );
      // Mise à jour d'ids existants : pas de croissance.
      expect(
        v.check(_components('a', [_kpi('root'), _kpi('c0-0')])).verdict,
        const ValidationAccepted(),
      );
      expect(
        _code(v.check(_components('a', [_kpi('root'), _kpi('nouveau')]))),
        'component_cap',
      );
    });

    group('root obligatoire dans chaque updateComponents (pdr-0102)', () {
      test('sans root : refusé missing_root', () {
        open('a');
        expect(_code(v.check(_components('a', [_kpi('x')]))), 'missing_root');
      });

      test(
        'sans root, les autres codes prioritaires priment (pdr-0102 D3)',
        () {
          // `bad_children` n'est pas atteignable côté Dart : `child`/`children`
          // ne sont pas des propriétés admises, `bad_property` les devance.
          final cases = <String, (List<Object?>, String)>{
            'liste vide': (<Object?>[], 'bad_component_count'),
            'trop longue': (
              [for (var i = 0; i < 101; i++) _kpi('c$i')],
              'bad_component_count',
            ),
            'élément non objet': (<Object?>['x'], 'bad_component'),
            'id manquant': (
              <Object?>[
                <String, Object?>{'component': 'KeyIndicator'},
              ],
              'bad_component',
            ),
            'id dupliqué': ([_kpi('x'), _kpi('x')], 'duplicate_component_id'),
            'composant hors liste': (
              <Object?>[
                {'id': 'x', 'component': 'Text'},
              ],
              'component_not_allowed',
            ),
            'propriété hors liste blanche': (
              <Object?>[
                {..._kpi('x'), 'style': 1},
              ],
              'bad_property',
            ),
          };
          for (final entry in cases.entries) {
            final fresh = GenesisMessageValidator(wire: GenesisWire.v10);
            fresh.check(_create('a'));
            expect(
              _code(fresh.check(_components('a', entry.value.$1))),
              entry.value.$2,
              reason: entry.key,
            );
          }
        },
      );

      test('avec root parmi d\'autres : accepté', () {
        open('a');
        expect(
          v.check(_components('a', [_kpi('x'), _kpi('root')])).verdict,
          const ValidationAccepted(),
        );
      });

      test('composant hors catalogue sans root : component_not_allowed', () {
        open('a');
        expect(
          _code(
            v.check(
              _components('a', [
                {'id': 'x', 'component': 'Text'},
              ]),
            ),
          ),
          'component_not_allowed',
        );
      });

      test('surface inconnue sans root : missing_root, sans compensation', () {
        final e = v.check(_components('ghost', [_kpi('x')]));
        expect(_code(e), 'missing_root');
        expect(e.compensations, isEmpty);
        expect(v.activeSurfaces, isEmpty);
        expect(v.blockedSurfaces, isEmpty);
      });

      test('refus du décodeur : missing_root prime sur bad_operation', () {
        open('a');
        final e = v.check(_components('a', [_kpi('x')]), decodable: false);
        expect(_code(e), 'missing_root');
      });

      test('surface active sans root : compensation (retrait, blocage)', () {
        open('a');
        final e = v.check(_components('a', [_kpi('x')]));
        expect(_code(e), 'missing_root');
        expect(e.compensations, ['a']);
        expect(v.activeSurfaces, isEmpty);
        expect(v.blockedSurfaces, {'a'});
      });

      test(
        'plafond atteint sans root : missing_root prime sur component_cap',
        () {
          open('a');
          for (var b = 0; b < 2; b++) {
            v.check(
              _components('a', [
                _kpi('root'),
                for (var i = 0; i < 99; i++) _kpi('c$b-$i'),
              ]),
            );
          }
          v.check(_components('a', [_kpi('root'), _kpi('c2')]));
          expect(_code(v.check(_components('a', [_kpi('n')]))), 'missing_root');
        },
      );
    });

    test('compensation : le refus retire la surface et la bloque', () {
      open('a');
      final e = v.check(
        _components('a', [
          {'id': 'root', 'component': 'Text'},
        ]),
      );
      expect(_code(e), 'component_not_allowed');
      expect(e.compensations, ['a']);
      expect(v.activeSurfaces, isEmpty);
      expect(v.blockedSurfaces, {'a'});
      expect(_code(v.check(_components('a', [_kpi()]))), 'unknown_surface');
      expect(_code(v.check(_data('a'))), 'unknown_surface');
      // Nouveau createSurface valide : la surface revit.
      expect(v.check(_create('a')).verdict, const ValidationAccepted());
      expect(v.blockedSurfaces, isEmpty);
      expect(
        v.check(_components('a', [_kpi()])).verdict,
        const ValidationAccepted(),
      );
    });

    test('un message mal formé dont le surfaceId est actif compense aussi', () {
      open('a');
      final m = _data('a', path: 'kpi');
      expect(v.check(m).compensations, ['a']);
    });

    test('compensation limitée à la surface visée', () {
      open('a');
      open('b');
      v.check(_data('a', path: 'kpi'));
      expect(v.activeSurfaces, {'b'});
    });

    test('deleteSurface absente : ignored', () {
      final e = v.check(_delete('ghost'));
      expect(e.verdict, const ValidationIgnored());
      expect(e.compensations, isEmpty);
    });

    test('deleteSurface active : accepté et retire', () {
      open('a');
      expect(v.check(_delete('a')).verdict, const ValidationAccepted());
      expect(v.activeSurfaces, isEmpty);
      expect(v.check(_delete('a')).verdict, const ValidationIgnored());
      expect(_code(v.check(_data('a'))), 'unknown_surface');
    });

    test('deleteSurface mal formée : refusée', () {
      expect(_code(v.check(_delete('a b'))), 'bad_surface_id');
    });

    test('reset() vide surfaces actives et bloquées', () {
      open('a');
      open('b');
      v.check(_data('a', path: 'kpi'));
      v.reset();
      expect(v.activeSurfaces, isEmpty);
      expect(v.blockedSurfaces, isEmpty);
      open('a');
    });

    test('agent et task sont recopiés, raw conservé', () {
      final m = _create('a');
      final e = v.check(m, agent: 'Qualité', task: 'task_1');
      expect(e.agent, 'Qualité');
      expect(e.task, 'task_1');
      expect(e.raw, m);
    });
  });

  group('message refusé par le décodeur (pdr-0096 D4)', () {
    test('sur une surface active : bad_operation, retirée et bloquée', () {
      open('a');
      final e = v.check(_components('a', [_kpi()]), decodable: false);
      expect(_code(e), 'bad_operation');
      expect(e.compensations, ['a']);
      expect(v.activeSurfaces, isEmpty);
      expect(v.blockedSurfaces, {'a'});
    });

    test('un createSurface refusé n est pas inscrit au registre', () {
      final e = v.check(_create('a'), decodable: false);
      expect(_code(e), 'bad_operation');
      expect(e.compensations, isEmpty);
      expect(v.activeSurfaces, isEmpty);
      // Le createSurface valide qui suit n'est pas un doublon.
      expect(v.check(_create('a')).verdict, const ValidationAccepted());
      expect(v.activeSurfaces, {'a'});
    });

    test('les règles sans état passent avant : too_large reste too_large', () {
      final big = <String, Object?>{
        ..._create('a'),
        'version': '1.0',
        'pad': 'x' * (64 * 1024 + 1),
      };
      expect(_code(v.check(big, decodable: false)), 'too_large');
    });

    test('version refusée : bad_version, pas bad_operation', () {
      final m = <String, Object?>{..._create('a'), 'version': 'v0.8'};
      expect(_code(v.check(m, decodable: false)), 'bad_version');
    });
  });

  group('ValidatedEnvelope', () {
    test('égalité par valeur, raw comparé en profondeur', () {
      ValidatedEnvelope mk(Object? x) => ValidatedEnvelope(
        raw: <String, Object?>{
          'a': <Object?>[
            <String, Object?>{'b': x},
          ],
        },
        agent: 'q',
        task: 't',
        verdict: const ValidationRejected('bad_pointer'),
      );
      expect(mk(1), mk(1));
      expect(mk(1).hashCode, mk(1).hashCode);
      expect(mk(1), isNot(mk(2)));
      expect(
        const ValidationRejected('a') == const ValidationRejected('b'),
        isFalse,
      );
    });

    test('immuable : raw non modifiable', () {
      final e = ValidatedEnvelope(
        raw: <String, Object?>{'a': 1},
        verdict: const ValidationAccepted(),
      );
      expect(() => e.raw['a'] = 2, throwsUnsupportedError);
    });
  });

  group('fixtures positives de l acte 1', () {
    test('séquence acceptée, trois temps dans l ordre', () {
      final dir = _contractsDir('v2');
      for (final f in [
        'act1-kpi.jsonl',
        'act1-trend.jsonl',
        'act1-reviews.jsonl',
        'act1-checklist.jsonl',
      ]) {
        final text = File('${dir.path}/examples/$f')
            .readAsStringSync()
            .replaceAll(r'${CATALOG_ID}', _cid);
        final kinds = <String>[];
        for (final l in const LineSplitter().convert(text)) {
          if (l.trim().isEmpty) continue;
          final m = Map<String, Object?>.from(jsonDecode(l) as Map);
          kinds.add(m.keys.firstWhere((k) => k != 'version'));
          expect(v.check(m).verdict, const ValidationAccepted(), reason: f);
        }
        expect(kinds, ['createSurface', 'updateComponents', 'updateDataModel']);
      }
      expect(v.activeSurfaces, {'kpi', 'trend', 'reviews', 'checklist'});
    });
  });

  group('fixtures positives de la liste des crashs (spec 012)', () {
    test('trois temps acceptés, surface crashes, sur un validateur neuf', () {
      for (final f in ['crashlist-global.jsonl', 'crashlist-android.jsonl']) {
        final fresh = GenesisMessageValidator(wire: GenesisWire.v10);
        final text = File('${_contractsDir('v2').path}/examples/$f')
            .readAsStringSync()
            .replaceAll(r'${CATALOG_ID}', _cid);
        final kinds = <String>[];
        for (final l in const LineSplitter().convert(text)) {
          if (l.trim().isEmpty) continue;
          final m = Map<String, Object?>.from(jsonDecode(l) as Map);
          kinds.add(m.keys.firstWhere((k) => k != 'version'));
          expect(fresh.check(m).verdict, const ValidationAccepted(), reason: f);
        }
        expect(kinds, ['createSurface', 'updateComponents', 'updateDataModel']);
        expect(fresh.activeSurfaces, {'crashes'});
      }
    });
  });

  group('acte 2 et correction iOS (spec 008)', () {
    const act1 = <String>[
      'act1-kpi',
      'act1-trend',
      'act1-reviews',
      'act1-checklist',
    ];
    const followUp = <String>[
      'act2-kpi',
      'act2-trend',
      'act2-reviews',
      'act2-checklist',
      'correction-ios-kpi',
      'correction-ios-trend',
      'correction-ios-reviews',
      'correction-ios-checklist',
    ];

    List<Map<String, Object?>> load(String name) => const LineSplitter()
        .convert(
          File('${_contractsDir('v2').path}/examples/$name.jsonl')
              .readAsStringSync()
              .replaceAll(r'${CATALOG_ID}', _cid),
        )
        .where((l) => l.trim().isNotEmpty)
        .map((l) => Map<String, Object?>.from(jsonDecode(l) as Map))
        .toList();

    test('l acte 1, puis l acte 2, puis la correction iOS sont acceptés', () {
      for (final name in [...act1, ...followUp]) {
        final messages = load(name);
        for (final m in messages) {
          expect(v.check(m).verdict, const ValidationAccepted(), reason: name);
        }
      }
      expect(v.activeSurfaces, {'kpi', 'trend', 'reviews', 'checklist'});
    });

    for (final name in followUp) {
      test('$name seule est refusée : unknown_surface', () {
        final messages = load(name);
        expect(messages, hasLength(1));
        expect(_code(v.check(messages.single)), 'unknown_surface');
      });
    }
  });

  group('acte 3 : Barre d actions et décision (spec 009)', () {
    const before = <String>[
      'act1-kpi',
      'act1-trend',
      'act1-reviews',
      'act1-checklist',
      'act2-kpi',
      'act2-trend',
      'act2-reviews',
      'act2-checklist',
    ];

    List<Map<String, Object?>> load(String name) => const LineSplitter()
        .convert(
          File('${_contractsDir('v2').path}/examples/$name.jsonl')
              .readAsStringSync()
              .replaceAll(r'${CATALOG_ID}', _cid),
        )
        .where((l) => l.trim().isNotEmpty)
        .map((l) => Map<String, Object?>.from(jsonDecode(l) as Map))
        .toList();

    void accept(String name) {
      for (final m in load(name)) {
        expect(v.check(m).verdict, const ValidationAccepted(), reason: name);
      }
    }

    test('actions est créée en trois temps après les actes 1 et 2', () {
      before.forEach(accept);
      final kinds = [
        for (final m in load('act2-actions'))
          m.keys.firstWhere((k) => k != 'version'),
      ];
      expect(kinds, ['createSurface', 'updateComponents', 'updateDataModel']);
      accept('act2-actions');
      expect(v.activeSurfaces, {
        'kpi',
        'trend',
        'reviews',
        'checklist',
        'actions',
      });
    });

    test('act3-block puis act3-validate (sous-chemin) sont acceptés', () {
      before.forEach(accept);
      accept('act2-actions');
      for (final name in ['act3-block', 'act3-validate']) {
        expect(load(name), hasLength(1));
        accept(name);
      }
      expect(v.activeSurfaces, {
        'kpi',
        'trend',
        'reviews',
        'checklist',
        'actions',
      });
    });

    for (final name in ['act3-block', 'act3-validate']) {
      test('$name seule est refusée : unknown_surface', () {
        expect(_code(v.check(load(name).single)), 'unknown_surface');
      });
    }
  });
}

Directory _contractsDir(String contract) {
  var dir = Directory.current.absolute;
  while (true) {
    final c = Directory('${dir.path}/contracts/a2ui/genesis/$contract');
    if (c.existsSync()) return c;
    if (dir.parent.path == dir.path) throw StateError('contracts/ introuvable');
    dir = dir.parent;
  }
}
