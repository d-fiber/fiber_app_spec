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

/// Checks the settings of the shell of an app: its sections, its native targets and the settings of each section.
@internal
final class AppRule extends SpecRule {
  /// The rule.
  const AppRule();

  @override
  void check(CheckContext context) {
    final app = context.index.app;
    context
      ..unique(names: app.sections.map((section) => section.name), path: 'app.sections')
      ..unique(names: app.targets.map((target) => target.id), path: 'app.targets');
    final fields = FieldChecker(context);
    for (final section in app.sections) {
      final path = 'app.sections[${section.name}]';
      fields.check(
        fields: section.settings.map((setting) => setting.field).toList(),
        path: path,
        owner: section.families,
      );
      for (final setting in section.settings) {
        final settingPath = '$path.fields[${setting.name}]';
        fields.availability(path: settingPath, availability: setting.availability, fallback: setting.fallback);
        _targets(context: context, setting: setting, path: settingPath);
      }
    }
  }

  void _targets({required CheckContext context, required SettingSpec setting, required String path}) {
    for (final target in setting.targets) {
      if (context.index.app.targetNamed(target) == null) {
        context.add(
          code: SpecProblemCode.unknownTarget,
          path: '$path.targets',
          message: 'names an unknown native target, "$target".',
        );
      }
    }
  }
}
