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

/// A node that builds another component of the description:
///
/// ```dart
/// const ComponentNodeSpec(component: 'TaskRow', parameters: <String, StandardValue>{'task': BindStandard('task')});
/// ```
final class ComponentNodeSpec extends NodeSpec {
  /// The component of the description the node builds, such as `TaskRow`.
  final String component;

  /// A node that builds [component].
  const ComponentNodeSpec({
    required this.component,
    super.id,
    super.facets,
    super.content,
    super.parameters,
    super.slots,
  });

  @override
  String get buildable => component;

  @override
  Map<String, Object?> get _builtJson => <String, Object?>{'component': component};

  @override
  void props(ParityProps props) {
    super.props(props);
    props.value(name: 'component', value: component);
  }
}
