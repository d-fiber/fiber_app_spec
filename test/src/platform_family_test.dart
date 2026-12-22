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

import 'package:fiber_app_spec/fiber_app_spec.dart';
import 'package:test/test.dart';

void main() {
  group('PlatformFamily.byName', () {
    test('finds each family by its name', () {
      // Arrange
      final names = PlatformFamily.values.map((family) => family.name);

      // Act
      final families = names.map(PlatformFamily.byName).toList();

      // Assert
      expect(families, PlatformFamily.values);
    });

    test('gives null for an unknown name', () {
      // Arrange
      const name = 'watch';

      // Act
      final family = PlatformFamily.byName(name);

      // Assert
      expect(family, isNull);
    });
  });

  group('HostPlatform.keysOf', () {
    test('gives the platforms a catalogue writes each value for, none on the web', () {
      // Arrange
      const families = PlatformFamily.values;

      // Act
      final keys = <List<HostPlatform>>[for (final family in families) HostPlatform.keysOf(family)];

      // Assert
      expect(keys, <List<HostPlatform>>[
        <HostPlatform>[HostPlatform.android, HostPlatform.ios],
        <HostPlatform>[HostPlatform.macos, HostPlatform.windows, HostPlatform.linux],
        <HostPlatform>[],
      ]);
    });
  });
}
