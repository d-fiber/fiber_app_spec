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

import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/spec/checking/context/check_context.dart';
import 'package:fiber_app_spec/src/spec/checking/standards/standard_checker.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/widgets/components/node_spec.dart';
import 'package:meta/meta.dart';

/// Checks the tree of nodes of a component: what each node builds, what it fills and sets, and the values it gives.
@internal
final class NodeChecker {
  final CheckContext _context;

  /// A checker that collects into [_context].
  const NodeChecker(this._context);

  /// Checks [node] and its children, the root of a tree written at [path].
  void check(NodeSpec node, {required String path}) {
    final nodePath = node.id.isEmpty ? path : '$path[${node.id}]';
    _built(node, path: nodePath);
    final standards = StandardChecker(_context);
    for (final value in node.values) {
      standards.check(value, path: nodePath);
    }
    for (final MapEntry(:key, value: children) in node.slots.entries) {
      for (var index = 0; index < children.length; index++) {
        check(children[index], path: '$nodePath.slots[$key][$index]');
      }
    }
  }

  void _built(NodeSpec node, {required String path}) {
    final name = node.widget ?? node.component;
    if ((node.widget == null) == (node.component == null)) {
      _context.add(SpecProblemCode.unknownWidget, path: path, message: 'builds a widget or a component, and only one.');
    } else if (!_context.index.isBuildable(name!)) {
      _context.add(SpecProblemCode.unknownWidget, path: path, message: 'builds an unknown widget, "$name".');
    } else {
      _members(node, path: path, name: name);
    }
  }

  void _members(NodeSpec node, {required String path, required String name}) {
    final index = _context.index;
    final widget = index.widgetNamed(name);
    final component = index.componentNamed(name);
    final slots = widget?.slots ?? component!.slots;
    final fields = <FieldSpec>[
      ...?widget?.content,
      ...?widget?.parameters,
      ...?component?.content,
      ...?component?.parameters,
    ];
    final facets = <String>[
      for (final style in index.styles)
        if (style.name == widget?.style) ...style.facets,
    ];
    for (final key in node.slots.keys) {
      if (!slots.any((slot) => slot.name == key)) {
        _context.add(SpecProblemCode.unknownMember, path: path, message: 'fills "$key", which $name does not have.');
      }
    }
    for (final key in <String>[...node.content.keys, ...node.parameters.keys]) {
      if (!fields.any((field) => field.name == key)) {
        _context.add(SpecProblemCode.unknownMember, path: path, message: 'sets "$key", which $name does not have.');
      }
    }
    for (final key in node.facets.keys) {
      if (!facets.contains(key)) {
        _context.add(SpecProblemCode.unknownFacet, path: path, message: 'sets "$key", which $name does not take.');
      }
    }
  }
}
