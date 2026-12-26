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

/// A list of values of one type, written `{"list": {"type": "FeedbackEffect", "items": [...]}}`.
final class ListStandard extends StandardValue {
  /// The type of the items, such as `FeedbackEffect`.
  final String type;

  /// The items, in their order.
  final List<StandardValue> items;

  /// A list of [items] of [type].
  const ListStandard({required this.type, required this.items});

  factory ListStandard._read(JsonReader json) {
    final list = json.object('list');
    final items = list.raw('items');
    if (items is! List<Object?>) {
      throw SpecFormatException(code: SpecErrorCode.notAList, path: list.pathOf('items'), message: 'expected a list.');
    }
    return ListStandard(
      type: list.string('type'),
      items: <StandardValue>[
        for (var index = 0; index < items.length; index++)
          StandardValue.read(items[index], path: '${list.pathOf('items')}[$index]'),
      ],
    );
  }

  @override
  bool get isConstant => items.every((item) => item.isConstant);

  @override
  String dartSource({required TokenResolver tokens, bool isInConstant = false, bool isThemeStatic = false}) {
    final isInner = isInConstant || isConstant;
    final values = items
        .map((item) => item.dartSource(tokens: tokens, isThemeStatic: isThemeStatic, isInConstant: isInner))
        .join(', ');
    return '${StandardValue._const(this, isInConstant: isInConstant)}<$type>[$values]';
  }

  @override
  Object toJson() => <String, Object?>{
    'list': <String, Object?>{
      'type': type,
      'items': <Object>[for (final item in items) item.toJson()],
    },
  };

  @override
  List<StandardValue> get children => items;

  @override
  ListStandard resolvedFor(HostPlatform platform) =>
      ListStandard(type: type, items: <StandardValue>[for (final item in items) item.resolvedFor(platform)]);

  @override
  ListStandard wrappedFor(PlatformFamily family) =>
      ListStandard(type: type, items: <StandardValue>[for (final item in items) item.wrappedFor(family)]);

  @override
  void props(ParityProps props) => props
    ..value(name: 'type', value: type)
    ..value(name: 'items', value: items);
}
