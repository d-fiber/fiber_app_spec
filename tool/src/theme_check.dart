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

import 'fiber_app_reader.dart';

/// The problems of the parts of the theme of [spec] against fiber_app, one line each: each class they extend exists,
/// and the getters it requires are those the description marks required.
List<String> themeProblems({required Spec spec, required FiberAppReader reader}) {
  final lines = <String>[];
  for (final part in spec.themeParts) {
    _base(
      path: 'themeParts[${part.name}]',
      baseClass: part.baseClass,
      fields: part.fields,
      reader: reader,
      lines: lines,
      groups: part.groups.map((group) => group.name).toList(),
    );
    for (final group in part.groups) {
      final path = 'themeParts[${part.name}].groups[${group.name}]';
      if (group.baseClass case final baseClass?)
        _base(path: path, baseClass: baseClass, fields: group.fields, reader: reader, lines: lines);
      final required = reader.requiredGettersOf(part.baseClass) ?? const <String>[];
      if (group.isRequired != required.contains(group.name)) {
        lines.add(
          '$path: ${group.isRequired ? 'required' : 'not required'} in the description, '
          '${required.contains(group.name) ? 'required' : 'not required'} by ${part.baseClass}',
        );
      }
    }
  }
  return lines;
}

void _base({
  required String path,
  required String baseClass,
  required List<FieldSpec> fields,
  required FiberAppReader reader,
  required List<String> lines,
  List<String> groups = const <String>[],
}) {
  final required = reader.requiredGettersOf(baseClass);
  if (required == null) {
    lines.add('$path: fiber_app has no $baseClass');
    return;
  }
  final described = <String>[
    for (final field in fields)
      if (field.isRequired) field.name,
  ];
  for (final name in required) {
    if (!described.contains(name) && !groups.contains(name)) {
      lines.add('$path.fields[$name]: required by $baseClass, not marked required in the description');
    }
  }
  for (final name in described) {
    if (!required.contains(name)) lines.add('$path.fields[$name]: required in the description, not by $baseClass');
  }
}
