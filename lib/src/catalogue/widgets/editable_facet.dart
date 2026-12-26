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
import 'package:fiber_app_spec/src/format/json_reader.dart';
import 'package:fiber_parity/fiber_parity.dart';
import 'package:meta/meta.dart';

/// One facet the user can edit on a widget in fiber forge, such as its `border`, and the section of the inspector that
/// shows it.
///
/// The inspector shows the editable facets of a widget in their order, each with the editors of the fields of its
/// facet, and nothing else; consecutive facets of the same [group] share one heading:
///
/// ```json
/// "facets": [
///   {"name": "shape"},
///   {"name": "border", "group": "Outline"},
///   {"name": "focusRing", "group": "Outline"},
///   {"name": "track.shape", "group": "Track"}
/// ]
/// ```
///
/// [name] is a facet of the style of the widget, such as `background`, a facet of one of its parts, written with the
/// part first, such as `track.shape`, or, for a widget without a style such as `Text`, a parameter of its raw widget,
/// such as `color`.
final class EditableFacet with Parity {
  /// The facet, such as `border` or `track.shape`, or the parameter, such as `color`.
  final String name;

  /// The heading of the section of the inspector that shows it, such as `Outline`, or null to show it on its own.
  final String? group;

  /// The editable facet [name].
  const EditableFacet({required this.name, this.group});

  /// Reads an editable facet from the JSON of a catalogue.
  @internal
  factory EditableFacet.read(JsonReader json) =>
      EditableFacet(name: json.string('name'), group: json.optionalString('group'));

  /// The editable facet as the JSON of a catalogue writes it.
  Map<String, Object?> toJson() => <String, Object?>{'name': name, 'group': ?group};

  @override
  void props(ParityProps props) => props
    ..value(name: 'name', value: name)
    ..value(name: 'group', value: group);
}
