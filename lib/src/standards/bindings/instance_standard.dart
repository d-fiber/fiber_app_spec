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

part of '../standard_value.dart';

/// An instance of a component of the description, with its parameters and the facets it sets over its own, written
/// `{"instance": {"component": "TaskRow", "parameters": {"title": {"bind": "task.title"}}}}`.
final class InstanceStandard extends StandardValue {
  /// The name of the component, such as `TaskRow`.
  final String component;

  /// The values of its parameters, by name.
  final Map<String, StandardValue> parameters;

  /// The values of its facets set over its own, by facet.
  final Map<String, StandardValue> facets;

  /// An instance of [component].
  const InstanceStandard({
    required this.component,
    this.parameters = const <String, StandardValue>{},
    this.facets = const <String, StandardValue>{},
  });

  factory InstanceStandard._read(JsonReader json) {
    final instance = json.object('instance');
    return InstanceStandard(
      component: instance.string('component'),
      parameters: StandardValue._map(instance.optionalObject('parameters')),
      facets: StandardValue._map(instance.optionalObject('facets')),
    );
  }

  List<StandardValue> get _values => <StandardValue>[...parameters.values, ...facets.values];

  @override
  bool get isConstant => false;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final arguments = <String>[
      for (final MapEntry(:key, :value) in <String, StandardValue>{...parameters, ...facets}.entries)
        '$key: ${value.dartSource(tokens: tokens, isThemeStatic: isThemeStatic)}',
    ];
    return '$component(${arguments.join(', ')})';
  }

  @override
  Object toJson() => <String, Object?>{
    'instance': <String, Object?>{
      'component': component,
      if (parameters.isNotEmpty) 'parameters': StandardValue._mapJson(parameters),
      if (facets.isNotEmpty) 'facets': StandardValue._mapJson(facets),
    },
  };

  @override
  List<StandardValue> get children => _values;

  @override
  void props(ParityProps props) => props
    ..value(name: 'component', value: component)
    ..value(name: 'parameters', value: parameters)
    ..value(name: 'facets', value: facets);
}
