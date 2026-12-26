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

/// Checks each widget: a name no component takes, its style, its variants, its parameters and its states.
@internal
final class WidgetsRule extends SpecRule {
  /// The rule.
  const WidgetsRule();

  @override
  void check(CheckContext context) {
    final index = context.index;
    context.unique(
      names: <String>[
        for (final widget in index.widgets) widget.name,
        for (final value in index.components) value.name,
      ],
      path: 'widgets',
    );
    final buildables = BuildableChecker(context);
    for (final widget in index.widgets) {
      final path = 'widgets[${widget.name}]';
      if (widget.style case final style? when !index.styles.any((known) => known.name == style)) {
        context.add(
          code: SpecProblemCode.unknownStyle,
          path: '$path.style',
          message: 'names an unknown style, "$style".',
        );
      }
      buildables
        ..variants(variants: widget.variants, path: path)
        ..parameters(
          path: path,
          families: widget.families,
          slots: widget.slots,
          content: widget.content,
          parameters: widget.parameters,
        );
      for (final state in widget.states) {
        if (!index.states.contains(state)) {
          context.add(
            code: SpecProblemCode.unknownState,
            path: '$path.states',
            message: 'names an unknown state, "$state".',
          );
        }
      }
    }
  }
}
