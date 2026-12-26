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

import 'package:fiber_app_spec/src/catalogue/checking/context/catalogue_context.dart';
import 'package:fiber_app_spec/src/catalogue/widgets/editable_facet.dart';
import 'package:fiber_app_spec/src/fields/field_spec.dart';
import 'package:fiber_app_spec/src/spec/problems/spec_problem_code.dart';
import 'package:fiber_app_spec/src/standards/standard_value.dart';
import 'package:fiber_app_spec/src/widgets/facets/facet_spec.dart';
import 'package:fiber_app_spec/src/widgets/styles/style_spec.dart';
import 'package:fiber_app_spec/src/widgets/widget_spec.dart';
import 'package:meta/meta.dart';

/// Checks the facets a widget of the catalogue lets the user edit, and that its values set only those.
@internal
final class EditableFacetsChecker {
  final CatalogueContext _context;

  /// A checker that collects into [_context].
  const EditableFacetsChecker(this._context);

  /// Checks [facets], the editable facets the catalogue lists at [path] for [widget].
  void check({required List<EditableFacet> facets, required String path, required WidgetSpec widget}) {
    final facetsPath = '$path.facets';
    final family = _context.family;
    if (!widget.families.contains(family)) {
      _context.add(
        code: SpecProblemCode.familyOutsideOwner,
        path: facetsPath,
        message: 'names ${family.name}, which ${widget.name} is not written for.',
      );
      return;
    }
    final editable = _editableOf(widget);
    final seen = <String>[];
    for (var index = 0; index < facets.length; index++) {
      final name = facets[index].name;
      final entryPath = '$facetsPath[$index]';
      if (seen.contains(name)) {
        _context.add(code: SpecProblemCode.duplicateName, path: entryPath, message: 'lists $name a second time.');
        continue;
      }
      seen.add(name);
      if (!editable.containsKey(name)) {
        _context.add(
          code: SpecProblemCode.unknownFacet,
          path: entryPath,
          message: widget.style == null
              ? 'lists $name, which is not a parameter of ${widget.rawWidget}.'
              : 'lists $name, which is not a facet of ${widget.style} or of one of its parts.',
        );
        continue;
      }
      if (editable[name] case final facet? when !facet.isWrittenFor(family)) {
        _context.add(
          code: SpecProblemCode.familyOutsideOwner,
          path: entryPath,
          message: 'lists $name, which is not written for ${family.name}.',
        );
      }
    }
  }

  /// Finds each facet or parameter [object], written at [path] for [widget], sets that [facets] does not list.
  void listed({
    required ObjectStandard object,
    required String path,
    required WidgetSpec widget,
    required List<EditableFacet> facets,
  }) {
    final names = facets.map((facet) => facet.name).toList();
    final style = _context.spec.styleNamed(widget.style ?? '');
    final isStyle = style != null && object.type == style.name;
    for (final MapEntry(key: name, value: value) in object.fields.entries) {
      final isPart = isStyle && _isPartOf(style: style, name: name) && value is ObjectStandard;
      final set = isPart ? value.fields.keys.map((field) => '$name.$field').toList() : <String>[name];
      for (final facet in set) {
        if (!names.contains(facet)) {
          _context.add(
            code: SpecProblemCode.unlistedFacet,
            path: path,
            message: 'sets $facet, which ${widget.name} does not list in its facets.',
          );
        }
      }
    }
  }

  Map<String, FacetSpec?> _editableOf(WidgetSpec widget) {
    final spec = _context.spec;
    final style = spec.styleNamed(widget.style ?? '');
    return <String, FacetSpec?>{
      for (final field in <FieldSpec>[...widget.content, ...widget.parameters]) field.name: null,
      if (style != null) ...<String, FacetSpec?>{
        for (final name in style.facets) name: spec.facetNamed(name),
        for (final part in style.parts)
          for (final name in spec.styleNamed(part.style)?.facets ?? const <String>[])
            '${part.name}.$name': spec.facetNamed(name),
      },
    };
  }

  static bool _isPartOf({required StyleSpec style, required String name}) =>
      style.parts.any((part) => part.name == name);
}
