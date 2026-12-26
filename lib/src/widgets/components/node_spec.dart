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

import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One node of the tree of a component: a widget of the description or another component, with its facets, its
/// parameters and the nodes of its slots.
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
final class NodeSpec with Parity {
  /// The name that tells the node apart among the nodes of its component, such as `label`, or empty.
  final String id;

  /// The widget of the description the node builds, or null when it builds a [component].
  final String? widget;

  /// The component of the description the node builds, or null when it builds a [widget].
  final String? component;

  /// The variant of the widget, the getter of its part of the theme, or null for the unnamed one.
  final String? variant;

  /// The value picked along each axis of the variants, by axis.
  final Map<String, String> axes;

  /// The value of each facet set on the node, by facet, over those of its style.
  final Map<String, StandardValue> facets;

  /// The value of each parameter of content set on the node, by parameter.
  final Map<String, StandardValue> content;

  /// The value of each other parameter set on the node, by parameter.
  final Map<String, StandardValue> parameters;

  /// The nodes of each slot, by slot, in their order.
  final Map<String, List<NodeSpec>> slots;

  /// A node that builds [widget] or [component].
  const NodeSpec({
    this.id = '',
    this.widget,
    this.component,
    this.variant,
    this.axes = const <String, String>{},
    this.facets = const <String, StandardValue>{},
    this.content = const <String, StandardValue>{},
    this.parameters = const <String, StandardValue>{},
    this.slots = const <String, List<NodeSpec>>{},
  });

  /// Reads a node from the JSON of a description.
  @internal
  factory NodeSpec.read(JsonReader json) {
    final slots = json.optionalObject('slots');
    final axes = json.optionalObject('axes');
    return NodeSpec(
      id: json.optionalString('id') ?? '',
      widget: json.optionalString('widget'),
      component: json.optionalString('component'),
      variant: json.optionalString('variant'),
      axes: <String, String>{
        if (axes != null)
          for (final key in axes.keys) key: axes.string(key),
      },
      facets: _values(json.optionalObject('facets')),
      content: _values(json.optionalObject('content')),
      parameters: _values(json.optionalObject('parameters')),
      slots: <String, List<NodeSpec>>{
        if (slots != null)
          for (final key in slots.keys) key: slots.objects(key, NodeSpec.read),
      },
    );
  }

  static Map<String, StandardValue> _values(JsonReader? json) => <String, StandardValue>{
    if (json != null)
      for (final key in json.keys) key: StandardValue.read(json.raw(key), path: json.pathOf(key)),
  };

  /// The node and every node below it, in the order of the tree.
  List<NodeSpec> get nodes => <NodeSpec>[
    this,
    for (final children in slots.values)
      for (final child in children) ...child.nodes,
  ];

  /// The values set on the node, those of its facets, its content and its parameters.
  List<StandardValue> get values => <StandardValue>[...facets.values, ...content.values, ...parameters.values];

  /// The node as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    if (id.isNotEmpty) 'id': id,
    if (widget case final value?) 'widget': value,
    if (component case final value?) 'component': value,
    if (variant case final value?) 'variant': value,
    if (axes.isNotEmpty) 'axes': axes,
    if (facets.isNotEmpty) 'facets': _json(facets),
    if (content.isNotEmpty) 'content': _json(content),
    if (parameters.isNotEmpty) 'parameters': _json(parameters),
    if (slots.isNotEmpty)
      'slots': <String, Object?>{
        for (final MapEntry(:key, :value) in slots.entries) key: <Object?>[for (final node in value) node.toJson()],
      },
  };

  static Map<String, Object?> _json(Map<String, StandardValue> values) => <String, Object?>{
    for (final MapEntry(:key, :value) in values.entries) key: value.toJson(),
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'id', value: id)
    ..value(name: 'widget', value: widget)
    ..value(name: 'component', value: component)
    ..value(name: 'variant', value: variant)
    ..value(name: 'axes', value: axes)
    ..value(name: 'facets', value: facets)
    ..value(name: 'content', value: content)
    ..value(name: 'parameters', value: parameters)
    ..value(name: 'slots', value: slots);
}
