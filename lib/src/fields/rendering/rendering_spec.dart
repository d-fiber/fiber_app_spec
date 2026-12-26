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

import 'package:fiber_app_spec/src/fields/rendering/render_status.dart';
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// How fiber_app draws a field or a variant, so that an editor tells what will not show yet, and why.
///
/// ```dart
/// const RenderingSpec(
///   status: RenderStatus.fallback,
///   reason: 'drawn as a ripple',
///   issue: 'https://github.com/d-fiber/fiber_app/issues/53',
/// );
/// ```
final class RenderingSpec with Parity {
  /// What fiber_app draws.
  final RenderStatus status;

  /// What is drawn in its place, or why it is not drawn, empty when it is drawn.
  final String reason;

  /// The address of the issue that tracks the drawing, or null when there is none.
  final String? issue;

  /// A rendering of [status].
  const RenderingSpec({required this.status, this.reason = '', this.issue});

  /// Reads a rendering from the JSON of a description; a status this version does not know reads as planned.
  @internal
  factory RenderingSpec.read(JsonReader json) => RenderingSpec(
    status: json.optionalEnum(key: 'status', values: RenderStatus.values) ?? RenderStatus.planned,
    reason: json.optionalString('reason') ?? '',
    issue: json.optionalString('issue'),
  );

  /// Whether fiber_app draws it.
  bool get isDrawn => status == RenderStatus.drawn;

  /// The rendering as the JSON of a description writes it.
  Map<String, Object?> toJson() => <String, Object?>{
    'status': status.name,
    if (reason.isNotEmpty) 'reason': reason,
    if (issue case final value?) 'issue': value,
  };

  @override
  void props(ParityProps props) => props
    ..value(name: 'status', value: status)
    ..value(name: 'reason', value: reason)
    ..value(name: 'issue', value: issue);
}
