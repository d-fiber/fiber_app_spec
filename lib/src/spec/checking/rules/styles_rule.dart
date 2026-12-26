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

/// Checks that each style names known facets and parts of known styles, each once.
@internal
final class StylesRule extends SpecRule {
  /// The rule.
  const StylesRule();

  @override
  void check(CheckContext context) {
    final index = context.index;
    final facetNames = index.facets.map((facet) => facet.name).toList();
    final styleNames = index.styles.map((style) => style.name).toList();
    for (final style in index.styles) {
      final path = 'styles[${style.name}]';
      context
        ..unique(names: style.facets, path: '$path.facets')
        ..unique(names: style.parts.map((part) => part.name), path: '$path.parts');
      for (final facet in style.facets) {
        if (!facetNames.contains(facet)) {
          context.add(
            code: SpecProblemCode.unknownFacet,
            path: '$path.facets',
            message: 'names an unknown facet, "$facet".',
          );
        }
      }
      for (final part in style.parts) {
        if (!styleNames.contains(part.style)) {
          context.add(
            code: SpecProblemCode.unknownStyle,
            path: '$path.parts[${part.name}]',
            message: 'names an unknown style, "${part.style}".',
          );
        }
      }
    }
  }
}
