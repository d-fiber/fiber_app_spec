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

part of 'spec_rule.dart';

/// Checks the fields of each value and of each of its variants.
@internal
final class ValuesRule extends SpecRule {
  /// The rule.
  const ValuesRule();

  @override
  void check(CheckContext context) {
    final checker = FieldChecker(context);
    for (final value in context.index.values) {
      final path = 'values[${value.name}]';
      switch (value) {
        case DataValueSpec(:final fields, :final typeParameters):
          checker.check(fields: fields, path: path, owner: PlatformFamily.values, typeParameters: typeParameters);
        case SealedValueSpec(:final variants, :final typeParameters):
          context.unique(names: variants.map((variant) => variant.name), path: '$path.variants');
          for (final variant in variants) {
            checker.check(
              fields: variant.fields,
              path: '$path.variants[${variant.name}]',
              owner: PlatformFamily.values,
              typeParameters: typeParameters,
            );
          }
        case ExtendedValueSpec() || ExternalValueSpec():
          break;
      }
    }
  }
}
