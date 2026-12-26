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

part of 'catalogue_rule.dart';

/// Checks the values the catalogue gives the tokens of each part of the theme: a known part written for the family,
/// known tokens, each written per platform, and no token of the family left without a value.
@internal
final class ThemeValuesRule extends CatalogueRule {
  /// The rule.
  const ThemeValuesRule();

  @override
  void check(CatalogueContext context) {
    for (final MapEntry(key: name, value: values) in context.theme.entries) {
      _part(values: values, context: context, path: 'theme[$name]', name: name);
    }
  }

  void _part({
    required Map<String, StandardValue> values,
    required CatalogueContext context,
    required String path,
    required String name,
  }) {
    final part = context.spec.themePartNamed(name);
    if (part == null) {
      context.add(code: SpecProblemCode.unknownThemePart, path: path, message: 'names a part the theme does not have.');
      return;
    }
    final family = context.family;
    if (!part.families.contains(family)) {
      context.add(
        code: SpecProblemCode.familyOutsideOwner,
        path: path,
        message: 'names ${family.name}, which $name is not written for.',
      );
      return;
    }
    final fields = _fieldsOf(part);
    final checker = CatalogueValueChecker(context);
    for (final MapEntry(key: key, value: value) in values.entries) {
      if (!fields.containsKey(key)) {
        context.add(
          code: SpecProblemCode.unknownMember,
          path: '$path[$key]',
          message: 'names a token $name does not have.',
        );
        continue;
      }
      checker
        ..platformMaps(value: value, path: '$path[$key]')
        ..standard(value: value, path: '$path[$key]');
    }
    for (final MapEntry(key: key, value: field) in fields.entries) {
      final isWritten = field.families?.contains(family) ?? true;
      if (isWritten && !values.containsKey(key)) {
        context.add(code: SpecProblemCode.missingValue, path: path, message: 'gives no value to $name.$key.');
      }
    }
  }

  /// The tokens of [part], by their path from the part: `small` for a field, `action.primary` for a field of a group.
  static Map<String, FieldSpec> _fieldsOf(ThemePartSpec part) => <String, FieldSpec>{
    for (final field in part.fields) field.name: field,
    for (final group in part.groups)
      for (final field in group.fields) '${group.name}.${field.name}': field,
  };
}
