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

part of '../node_spec.dart';

/// A node that builds a widget of the description, in one of its variants:
///
/// ```dart
/// const WidgetNodeSpec(widget: 'Button', variant: 'primary', axes: <String, String>{'size': 'small'});
/// ```
final class WidgetNodeSpec extends NodeSpec {
  /// The widget of the description the node builds, such as `Button`.
  final String widget;

  /// The variant of the widget, the getter of its part of the theme, or null for the unnamed one.
  final String? variant;

  /// The value picked along each axis of the variants, by axis.
  final Map<String, String> axes;

  /// A node that builds [widget].
  const WidgetNodeSpec({
    required this.widget,
    this.variant,
    this.axes = const <String, String>{},
    super.id,
    super.facets,
    super.content,
    super.parameters,
    super.slots,
  });

  @override
  String get buildable => widget;

  @override
  Map<String, Object?> get _builtJson => <String, Object?>{
    'widget': widget,
    if (variant case final value?) 'variant': value,
    if (axes.isNotEmpty) 'axes': axes,
  };

  @override
  void props(ParityProps props) {
    super.props(props);
    props
      ..value(name: 'widget', value: widget)
      ..value(name: 'variant', value: variant)
      ..value(name: 'axes', value: axes);
  }
}
