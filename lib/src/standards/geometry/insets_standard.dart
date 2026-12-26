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

/// Space around the four sides, written `{"insets": {"all": 16}}`, `{"insets": {"left": 16, "top": 8}}`, or by the
/// start and the end of the reading, `{"insets": {"start": 16, "end": 8}}`, which follows a right-to-left language.
final class InsetsStandard extends StandardValue {
  /// The space on the left, or on the start when [isDirectional].
  final num left;

  /// The space on the top.
  final num top;

  /// The space on the right, or on the end when [isDirectional].
  final num right;

  /// The space on the bottom.
  final num bottom;

  /// Whether [left] and [right] are the start and the end of the reading.
  final bool isDirectional;

  /// The space [left], [top], [right] and [bottom].
  const InsetsStandard({required this.left, required this.top, required this.right, required this.bottom})
    : isDirectional = false;

  /// The space [start], [top], [end] and [bottom], the start and the end following the reading.
  const InsetsStandard.directional({required num start, required this.top, required num end, required this.bottom})
    : left = start,
      right = end,
      isDirectional = true;

  /// The same space [value] on every side.
  const InsetsStandard.all(num value) : this(left: value, top: value, right: value, bottom: value);

  factory InsetsStandard._read(JsonReader json) {
    final insets = json.object('insets');
    final all = insets.optionalNumber('all');
    if (all != null) return InsetsStandard.all(all);
    num side(String key) => insets.optionalNumber(key) ?? 0;
    if (insets.has('start') || insets.has('end')) {
      return InsetsStandard.directional(
        start: side('start'),
        top: side('top'),
        end: side('end'),
        bottom: side('bottom'),
      );
    }
    return InsetsStandard(left: side('left'), top: side('top'), right: side('right'), bottom: side('bottom'));
  }

  bool get _isEven => left == top && top == right && right == bottom;

  @override
  bool get isConstant => true;

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final prefix = StandardValue._const(value: this, isInConstant: isInConstant);
    const number = StandardValue._number;
    if (_isEven) return '${prefix}EdgeInsets.all(${number(left)})';
    final sides = <num>[left, top, right, bottom].map(number).join(', ');
    return isDirectional ? '${prefix}EdgeInsetsDirectional.fromSTEB($sides)' : '${prefix}EdgeInsets.fromLTRB($sides)';
  }

  @override
  Object toJson() => <String, Object?>{
    'insets': _isEven
        ? <String, Object?>{'all': left}
        : isDirectional
        ? <String, Object?>{'start': left, 'top': top, 'end': right, 'bottom': bottom}
        : <String, Object?>{'left': left, 'top': top, 'right': right, 'bottom': bottom},
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'left', value: left)
    ..value(name: 'top', value: top)
    ..value(name: 'right', value: right)
    ..value(name: 'bottom', value: bottom)
    ..value(name: 'isDirectional', value: isDirectional);
}
