// Copyright (C) 2026 Fiber
//
// All rights reserved. This script, including its code and logic, is the
// exclusive property of Fiber. Redistribution, reproduction,
// or modification of any part of this script is strictly prohibited
// without prior written permission from Fiber.
//
// Conditions of use:
// - The code may not be copied, duplicated, or used, in whole or in part,
//   for any purpose without explicit authorization.
// - Redistribution of this code, with or without modification, is not
//   permitted unless expressly agreed upon by Fiber.
// - The name "Fiber" and any associated branding, logos, or
//   trademarks may not be used to endorse or promote derived products
//   or services without prior written approval.
//
// Disclaimer:
// THIS SCRIPT AND ITS CODE ARE PROVIDED "AS IS" WITHOUT WARRANTY OF ANY KIND,
// EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE, OR NON-INFRINGEMENT. IN NO EVENT SHALL
// Fiber BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
// EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING BUT NOT LIMITED TO LOSS OF USE,
// DATA, PROFITS, OR BUSINESS INTERRUPTION) ARISING OUT OF OR RELATED TO THE USE
// OR INABILITY TO USE THIS SCRIPT, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
//
// Unauthorized copying or reproduction of this script, in whole or in part,
// is a violation of applicable intellectual property laws and will result
// in legal action.

import 'package:fiber_app_spec/fiber_app_spec.dart';

const List<String> _ownFieldKeys = <String>['doc', 'min', 'max', 'unit', 'families'];

/// The differences of [described] from [exposed], what fiber_app exposes, one line each by path, such as
/// `facets[border].fields[width].type: "double?" in the description, "States<double>?" in fiber_app`.
///
/// Only what fiber_app says is compared: the docs, the bounds, the units and the families of the fields, and the
/// parts of the theme, are the description's own.
List<String> specDifferences({required Spec described, required Spec exposed}) {
  final lines = <String>[];
  if (described.fiberApp != exposed.fiberApp) {
    lines.add('fiberApp: "${described.fiberApp}" in the description, "${exposed.fiberApp}" in fiber_app');
  }
  _compare(path: 'states', described: described.states.toJson(), exposed: exposed.states.toJson(), lines: lines);
  _compare(
    path: 'facets',
    described: _list(described.facets.map((facet) => facet.toJson())),
    exposed: _list(exposed.facets.map((facet) => facet.toJson())),
    lines: lines,
  );
  _compare(
    path: 'styles',
    described: _list(described.styles.map(_style)),
    exposed: _list(exposed.styles.map(_style)),
    lines: lines,
  );
  _compare(
    path: 'widgets',
    described: _list(described.widgets.map((widget) => widget.toJson())),
    exposed: _list(exposed.widgets.map((widget) => widget.toJson())),
    lines: lines,
  );
  _compare(
    path: 'values',
    described: _list(described.values.map((value) => value.toJson())),
    exposed: _list(exposed.values.map((value) => value.toJson())),
    lines: lines,
  );
  _compare(
    path: 'enums',
    described: _list(described.enums.map(_enum)),
    exposed: _list(exposed.enums.map(_enum)),
    lines: lines,
  );
  return lines;
}

Map<String, Object?> _style(StyleSpec style) => <String, Object?>{
  'name': style.name,
  'file': style.file,
  'facets': style.facets,
};

Map<String, Object?> _enum(EnumSpec value) => value.origin == EnumOrigin.external
    ? <String, Object?>{'name': value.name, 'origin': value.origin.name}
    : value.toJson();

List<Object?> _list(Iterable<Map<String, Object?>> items) => items.map(_bare).toList();

/// [json] without what the description says on its own.
Object? _bare(Object? json) {
  if (json is List<Object?>) return json.map(_bare).toList();
  if (json is! Map<String, Object?>) return json;
  final isField = json.containsKey('type') && json['type'] is String;
  return <String, Object?>{
    for (final MapEntry(:key, :value) in json.entries)
      if (key != 'doc' && !(isField && _ownFieldKeys.contains(key))) key: _bare(value),
  };
}

void _compare({
  required String path,
  required Object? described,
  required Object? exposed,
  required List<String> lines,
}) {
  if (described is Map<String, Object?> && exposed is Map<String, Object?>) {
    for (final key in <String>{...described.keys, ...exposed.keys}) {
      _compare(path: '$path.$key', described: described[key], exposed: exposed[key], lines: lines);
    }
    return;
  }
  if (described is List<Object?> && exposed is List<Object?> && _isNamed(described) && _isNamed(exposed)) {
    final describedNames = described.map(_nameOf).toList();
    final exposedNames = exposed.map(_nameOf).toList();
    for (final name in exposedNames) {
      if (!describedNames.contains(name)) lines.add('$path[$name]: in fiber_app, not in the description');
    }
    for (final name in describedNames) {
      if (!exposedNames.contains(name)) lines.add('$path[$name]: in the description, not in fiber_app');
    }
    final common = <String>[
      for (final name in exposedNames)
        if (describedNames.contains(name)) name,
    ];
    final describedOrder = <String>[
      for (final name in describedNames)
        if (common.contains(name)) name,
    ];
    if (describedOrder.join(',') != common.join(',') && path.endsWith('fields')) {
      lines.add(
        '$path: in the order ${describedOrder.join(', ')} in the description, ${common.join(', ')} in fiber_app',
      );
    }
    for (final name in common) {
      _compare(
        path: '$path[$name]',
        described: described[describedNames.indexOf(name)],
        exposed: exposed[exposedNames.indexOf(name)],
        lines: lines,
      );
    }
    return;
  }
  if (_text(described) != _text(exposed)) {
    lines.add('$path: ${_text(described)} in the description, ${_text(exposed)} in fiber_app');
  }
}

bool _isNamed(List<Object?> items) => items.every((item) => item is Map<String, Object?> && item['name'] is String);

String _nameOf(Object? item) => (item! as Map<String, Object?>)['name']! as String;

String _text(Object? value) => switch (value) {
  null => 'nothing',
  final String text => '"$text"',
  _ => '$value',
};
