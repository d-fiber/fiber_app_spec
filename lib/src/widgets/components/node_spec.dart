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

import 'package:fiber_app_spec/src/format/errors/spec_error_code.dart';
import 'package:fiber_app_spec/src/format/errors/spec_format_exception.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

part 'nodes/component_node_spec.dart';
part 'nodes/widget_node_spec.dart';

/// One node of the tree of a component: a [WidgetNodeSpec] builds a widget of the description, a [ComponentNodeSpec]
/// another component, each with its facets, its parameters and the nodes of its slots.
///
/// Any value of a node may be bound to the provider of a view with a `BindStandard`. A frame lays out its
/// `children` slot, and a node placed in it takes its place from its own facets:
///
/// ```json
/// {
///   "widget": "Pressable",
///   "facets": { "background": { "object": { "type": "BackgroundFacet", "fields": { } } } },
///   "parameters": { "onTap": { "action": { "method": "save" } } },
///   "slots": { "child": [ { "widget": "Text", "content": { "text": { "string": "task.save" } } } ] }
/// }
/// ```
sealed class NodeSpec with Parity {
  /// The name that tells the node apart among the nodes of its component, such as `label`, or empty.
  final String id;

  /// The value of each facet set on the node, by facet, over those of its style.
  final Map<String, StandardValue> facets;

  /// The value of each parameter of content set on the node, by parameter.
  final Map<String, StandardValue> content;

  /// The value of each other parameter set on the node, by parameter.
  final Map<String, StandardValue> parameters;

  /// The nodes of each slot, by slot, in their order.
  final Map<String, List<NodeSpec>> slots;

  /// A node with the values every node takes.
  const NodeSpec({
    this.id = '',
    this.facets = const <String, StandardValue>{},
    this.content = const <String, StandardValue>{},
    this.parameters = const <String, StandardValue>{},
    this.slots = const <String, List<NodeSpec>>{},
  });

  /// Reads a node from the JSON of a description: it names a `widget` or a `component`, and only one.
  @internal
  factory NodeSpec.read(JsonReader json) {
    final slotsJson = json.optionalObject('slots');
    final id = json.optionalString('id') ?? '';
    final facets = _values(json.optionalObject('facets'));
    final content = _values(json.optionalObject('content'));
    final parameters = _values(json.optionalObject('parameters'));
    final slots = <String, List<NodeSpec>>{
      if (slotsJson != null)
        for (final key in slotsJson.keys) key: slotsJson.objects(key: key, read: NodeSpec.read),
    };
    final widget = json.optionalString('widget');
    final component = json.optionalString('component');
    if (widget != null && component != null) {
      throw SpecFormatException(
        code: SpecErrorCode.conflictingKeys,
        path: json.pathOf('component'),
        message: 'a node builds a widget or a component, and only one.',
      );
    }
    if (component != null) {
      return ComponentNodeSpec(
        component: component,
        id: id,
        facets: facets,
        content: content,
        parameters: parameters,
        slots: slots,
      );
    }
    final axes = json.optionalObject('axes');
    return WidgetNodeSpec(
      widget: widget ?? (throw json.missing('widget')),
      variant: json.optionalString('variant'),
      axes: <String, String>{
        if (axes != null)
          for (final key in axes.keys) key: axes.string(key),
      },
      id: id,
      facets: facets,
      content: content,
      parameters: parameters,
      slots: slots,
    );
  }

  static Map<String, StandardValue> _values(JsonReader? json) => <String, StandardValue>{
    if (json != null)
      for (final key in json.keys) key: StandardValue.read(json: json.raw(key), path: json.pathOf(key)),
  };

  /// The name of the widget or of the component the node builds, such as `Pressable`.
  String get buildable;

  /// The node and every node below it, in the order of the tree.
  List<NodeSpec> get nodes => <NodeSpec>[
    this,
    for (final children in slots.values)
      for (final child in children) ...child.nodes,
  ];

  /// The values set on the node, those of its facets, its content and its parameters.
  List<StandardValue> get values => <StandardValue>[...facets.values, ...content.values, ...parameters.values];

  /// The keys that say what the node builds, written first.
  Map<String, Object?> get _builtJson;

  /// The node as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    if (id.isNotEmpty) 'id': id,
    ..._builtJson,
    if (facets.isNotEmpty) 'facets': _json(facets),
    if (content.isNotEmpty) 'content': _json(content),
    if (parameters.isNotEmpty) 'parameters': _json(parameters),
    if (slots.isNotEmpty)
      'slots': <String, Object?>{
        for (final MapEntry(:key, :value) in slots.entries) key: value.map((node) => node.toJson()).toList(),
      },
  };

  static Map<String, Object?> _json(Map<String, StandardValue> values) => <String, Object?>{
    for (final MapEntry(:key, :value) in values.entries) key: value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'id', value: id)
    ..value(name: 'facets', value: facets)
    ..value(name: 'content', value: content)
    ..value(name: 'parameters', value: parameters)
    ..value(name: 'slots', value: slots);
}
