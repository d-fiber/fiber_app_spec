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

import 'package:analyzer/dart/ast/ast.dart';
import 'package:fiber_app_spec/fiber_app_spec.dart';

import 'source_index.dart';

/// The values and enums a description needs, read from fiber_app, with the names it takes from Flutter and Dart.
final class ReadTypes {
  /// The classes of fiber_app, in the order they were reached.
  final List<ValueSpec> values;

  /// The enums of fiber_app, in the order they were reached.
  final List<EnumSpec> enums;

  /// The names fiber_app does not declare, such as `Color`, sorted.
  final List<String> externalNames;

  /// Types reached and found.
  const ReadTypes({required this.values, required this.enums, required this.externalNames});
}

/// Reads, from the sources of fiber_app, what a description says about them: the facets, the styles, the widgets,
/// the values and enums, and the states.
final class FiberAppReader {
  /// The types every description knows without declaring them.
  static const List<String> builtInTypes = <String>[
    'bool',
    'int',
    'double',
    'num',
    'String',
    'Object',
    'dynamic',
    'void',
    'List',
  ];

  /// The sources of fiber_app.
  final SourceIndex index;

  /// The enums fiber_app takes from Flutter and Dart, such as `Axis`, so that a default of one is read as a value of
  /// the enum.
  final List<String> externalEnums;

  /// Faults found while reading, such as a facet without its class.
  final List<String> faults = <String>[];

  /// A reader of [index].
  FiberAppReader(this.index, {this.externalEnums = const <String>[]});

  /// The states of `StyleState`, in their order, split into the states of a layer and the layers.
  StatesSpec readStates() {
    final state = _enum('StyleState');
    if (state == null) {
      faults.add('StyleState is not found.');
      return const StatesSpec(inLayer: <String>[], layers: <String>[]);
    }
    final layerOrder = <String>[];
    for (final member in state.body.members) {
      if (member is! FieldDeclaration) continue;
      for (final variable in member.fields.variables) {
        final list = variable.initializer;
        if (variable.name.lexeme != 'layerOrder' || list is! ListLiteral) continue;
        for (final element in list.elements) {
          switch (element) {
            case PrefixedIdentifier(:final identifier):
              layerOrder.add(identifier.name);
            case SimpleIdentifier(:final name):
              layerOrder.add(name);
            default:
              faults.add('StyleState.layerOrder holds "${element.toSource()}", not a state.');
          }
        }
      }
    }
    final names = <String>[for (final constant in state.body.constants) constant.name.lexeme];
    return StatesSpec(
      inLayer: <String>[
        for (final name in names)
          if (!layerOrder.contains(name)) name,
      ],
      layers: layerOrder,
    );
  }

  /// Every facet, in the order of `FacetKind`.
  List<FacetSpec> readFacets() {
    final kind = _enum('FacetKind');
    if (kind == null) {
      faults.add('FacetKind is not found.');
      return const <FacetSpec>[];
    }
    final mixins = _facetMixins();
    final facets = <FacetSpec>[];
    for (final constant in kind.body.constants) {
      final name = constant.name.lexeme;
      var families = PlatformFamily.values;
      var listedFields = <String>[];
      for (final argument in constant.arguments?.argumentList.arguments ?? const <Argument>[]) {
        final expression = argument.argumentExpression;
        if (argument is NamedArgument) {
          if (argument.name.lexeme == 'families') families = _families(expression);
          if (argument.name.lexeme == 'fields') listedFields = _strings(expression);
        } else if (expression is StringLiteral && expression.stringValue != name) {
          faults.add('FacetKind.$name names its parameter "${expression.stringValue}".');
        }
      }
      final mixin = mixins[name];
      if (mixin == null) {
        faults.add('No mixin is marked @FacetMixin(FacetKind.$name).');
        continue;
      }
      final declaration = index.single(mixin.className);
      final node = declaration?.node;
      if (declaration == null || node is! ClassDeclaration) {
        faults.add('The class ${mixin.className} of the facet $name is not found once.');
        continue;
      }
      final fields = _constructorFields(node, className: mixin.className);
      final fieldNames = <String>[for (final field in fields) field.name];
      if (listedFields.join(',') != fieldNames.join(',')) {
        faults.add('FacetKind.$name lists the fields $listedFields, but ${mixin.className} has $fieldNames.');
      }
      facets.add(
        FacetSpec(
          name: name,
          className: mixin.className,
          mixin: mixin.name,
          families: families,
          doc: docOf(node.documentationComment),
          file: declaration.file,
          fields: fields,
        ),
      );
    }
    return facets;
  }

  /// Every class of fiber_app that extends `Style` or `ComposedStyle`, sorted by name.
  List<StyleSpec> readStyles() {
    final facetOfMixin = <String, String>{for (final MapEntry(:key, :value) in _facetMixins().entries) value.name: key};
    final styles = <StyleSpec>[];
    for (final name in index.declarations.keys.toList()..sort()) {
      final declaration = index.single(name);
      final node = declaration?.node;
      if (declaration == null || node is! ClassDeclaration || node.abstractKeyword != null) continue;
      final superclass = node.extendsClause?.superclass.name.lexeme;
      if (superclass != 'Style' && superclass != 'ComposedStyle') continue;
      final facets = <String>[
        for (final mixin in node.withClause?.mixinTypes ?? const <NamedType>[]) ?facetOfMixin[mixin.name.lexeme],
      ];
      styles.add(StyleSpec(name: name, doc: docOf(node.documentationComment), file: declaration.file, facets: facets));
    }
    return styles;
  }

  /// The widgets of [described], read again from their classes and from the list of generated widgets.
  List<WidgetSpec> readWidgets(List<WidgetSpec> described) => <WidgetSpec>[
    for (final widget in described) ?_readWidget(widget),
  ];

  /// The values and enums reached from [seeds], each type of a field followed until nothing new is found.
  ///
  /// The classes of [described], such as the facets and the styles, are followed but not listed, and neither are the
  /// variants of a sealed class.
  ReadTypes readTypes(Iterable<TypeSpec> seeds, {List<String> described = const <String>[]}) {
    final queue = <String>[for (final seed in seeds) ...seed.names];
    final seen = <String>{};
    final values = <ValueSpec>[];
    final enums = <EnumSpec>[];
    final externals = <String>{};
    void reach(Iterable<FieldSpec> fields) {
      for (final field in fields) {
        queue.addAll(field.type.names);
      }
    }

    while (queue.isNotEmpty) {
      final name = queue.removeAt(0);
      if (!seen.add(name) || builtInTypes.contains(name)) continue;
      final declarations = index.declarations[name];
      if (declarations == null) {
        externals.add(name);
        continue;
      }
      if (declarations.length > 1) {
        faults.add('$name is declared in ${declarations.map((found) => found.file).join(' and ')}.');
        continue;
      }
      final declaration = declarations.single;
      switch (declaration.node) {
        case final EnumDeclaration node:
          enums.add(
            EnumSpec(
              name: name,
              origin: EnumOrigin.fiber,
              doc: docOf(node.documentationComment),
              file: declaration.file,
              values: <EnumValueSpec>[
                for (final constant in node.body.constants)
                  EnumValueSpec(name: constant.name.lexeme, doc: docOf(constant.documentationComment)),
              ],
            ),
          );
        case final ClassDeclaration node:
          final value = _value(node, declaration.file);
          values.add(value);
          reach(value.fields);
          for (final variant in value.variants) {
            reach(variant.fields);
          }
        default:
          faults.add('$name is not a class nor an enum.');
      }
    }
    final typeParameters = <String>{for (final value in values) ...value.typeParameters};
    final variants = <String>{
      for (final value in values)
        for (final variant in value.variants) variant.name,
    };
    return ReadTypes(
      values: <ValueSpec>[
        for (final value in values)
          if (!described.contains(value.name) && !variants.contains(value.name)) value,
      ],
      enums: enums,
      externalNames: externals.where((name) => !typeParameters.contains(name)).toList()..sort(),
    );
  }

  /// The getters [className] and the classes it extends declare without a body, such as `primary` of
  /// `BaseActionColors`, sorted, or null when the class is not found.
  List<String>? requiredGettersOf(String className) {
    final declarations = index.declarations[className];
    if (declarations == null) return null;
    final names = <String>{};
    for (final declaration in declarations) {
      final node = declaration.node;
      if (node is! ClassDeclaration) continue;
      for (final member in node.body.members) {
        if (member is MethodDeclaration && member.isGetter && member.body is EmptyFunctionBody && !member.isStatic) {
          names.add(member.name.lexeme);
        }
      }
      final superclass = node.extendsClause?.superclass.name.lexeme;
      if (superclass != null) names.addAll(requiredGettersOf(superclass) ?? const <String>[]);
    }
    return names.toList()..sort();
  }

  /// The getters with a body that [className] and the classes it extends declare, by name, with the expression
  /// they give, such as `pressed` of `FamilyInteraction`, or null when the class is not found.
  Map<String, String>? givenGettersOf(String className) {
    final declarations = index.declarations[className];
    if (declarations == null) return null;
    final getters = <String, String>{};
    for (final declaration in declarations) {
      final node = declaration.node;
      if (node is! ClassDeclaration) continue;
      final superclass = node.extendsClause?.superclass.name.lexeme;
      if (superclass != null) getters.addAll(givenGettersOf(superclass) ?? const <String, String>{});
      for (final member in node.body.members) {
        if (member is MethodDeclaration && member.isGetter && member.body is! EmptyFunctionBody && !member.isStatic) {
          final body = member.body;
          getters[member.name.lexeme] = body is ExpressionFunctionBody ? body.expression.toSource() : '';
        }
      }
    }
    return getters;
  }

  ValueSpec _value(ClassDeclaration node, String file) {
    final name = node.namePart.typeName.lexeme;
    final typeParameters = <String>[
      for (final parameter in node.namePart.typeParameters?.typeParameters ?? const <TypeParameter>[])
        parameter.name.lexeme,
    ];
    final doc = docOf(node.documentationComment);
    if (node.sealedKeyword != null) {
      return ValueSpec(
        name: name,
        kind: ValueKind.sealed,
        typeParameters: typeParameters,
        doc: doc,
        file: file,
        variants: _variants(node),
      );
    }
    if (node.abstractKeyword != null) {
      return ValueSpec(name: name, kind: ValueKind.extended, typeParameters: typeParameters, doc: doc, file: file);
    }
    return ValueSpec(
      name: name,
      kind: ValueKind.data,
      typeParameters: typeParameters,
      doc: doc,
      file: file,
      fields: _constructorFields(node, className: name),
    );
  }

  List<VariantSpec> _variants(ClassDeclaration base) {
    final baseName = base.namePart.typeName.lexeme;
    final factories = <String, ConstructorDeclaration>{};
    for (final member in base.body.members) {
      if (member is ConstructorDeclaration && member.factoryKeyword != null) {
        final target = member.redirectedConstructor?.type.name.lexeme;
        if (target != null) factories.putIfAbsent(target, () => member);
      }
    }
    final order = factories.keys.toList();
    final variants = <VariantSpec>[];
    for (final MapEntry(key: name, value: declarations) in index.declarations.entries) {
      for (final declaration in declarations) {
        final node = declaration.node;
        if (node is! ClassDeclaration || node.abstractKeyword != null || node.sealedKeyword != null) continue;
        if (node.extendsClause?.superclass.name.lexeme != baseName) continue;
        final factory = factories[name];
        variants.add(
          VariantSpec(
            name: name,
            constructor: factory?.name?.lexeme,
            doc: docOf(node.documentationComment),
            fields: factory == null
                ? _constructorFields(node, className: name)
                : _withDefaults(
                    _parameters(factory.parameters, node, className: name),
                    _constructorFields(node, className: name),
                  ),
          ),
        );
      }
    }
    int rank(VariantSpec variant) {
      final position = order.indexOf(variant.name);
      return position < 0 ? order.length : position;
    }

    variants.sort((a, b) {
      final byRank = rank(a).compareTo(rank(b));
      return byRank != 0 ? byRank : a.name.compareTo(b.name);
    });
    return variants;
  }

  /// [fields] of a redirecting factory, which cannot hold defaults, with those of the constructor it redirects to.
  static List<FieldSpec> _withDefaults(List<FieldSpec> fields, List<FieldSpec> target) => <FieldSpec>[
    for (final field in fields)
      FieldSpec(
        name: field.name,
        type: field.type,
        doc: field.doc,
        isRequired: field.isRequired,
        isPositional: field.isPositional,
        defaultValue: field.defaultValue ?? _fieldNamed(target, field.name)?.defaultValue,
      ),
  ];

  static FieldSpec? _fieldNamed(List<FieldSpec> fields, String name) {
    for (final field in fields) {
      if (field.name == name) return field;
    }
    return null;
  }

  WidgetSpec? _readWidget(WidgetSpec described) {
    final declaration = index.single(described.rawWidget);
    final node = declaration?.node;
    if (declaration == null || node is! ClassDeclaration) {
      faults.add('The widget ${described.rawWidget} is not found once.');
      return null;
    }
    final doc = docOf(node.documentationComment);
    if (described.variants == null) {
      final fields = _constructorFields(
        node,
        className: described.rawWidget,
      ).where((field) => field.name != 'style').toList();
      return WidgetSpec(
        name: described.name,
        rawWidget: described.rawWidget,
        style: described.style,
        families: described.families,
        doc: doc,
        file: declaration.file,
        slots: <SlotSpec>[
          for (final field in fields)
            if (_isWidget(field.type)) _slotOf(field),
        ],
        parameters: <FieldSpec>[
          for (final field in fields)
            if (!_isWidget(field.type)) field,
        ],
      );
    }
    final generated = _generatedWidget(described.name);
    if (generated == null) {
      faults.add('The generated widget ${described.name} is not in the list of themed widgets.');
      return null;
    }
    return WidgetSpec(
      name: described.name,
      rawWidget: generated.rawWidget,
      style: generated.style,
      families: described.families,
      doc: doc,
      file: declaration.file,
      kind: WidgetKind.themed,
      slots: <SlotSpec>[
        for (final field in generated.parameters)
          if (_isWidget(field.type)) _slotOf(field),
      ],
      parameters: <FieldSpec>[
        for (final field in generated.parameters)
          if (!_isWidget(field.type)) field,
      ],
      variants: WidgetVariantsSpec(
        themePart: generated.themePart,
        unnamed: generated.unnamed,
        excluded: generated.excluded,
      ),
    );
  }

  _GeneratedWidget? _generatedWidget(String name) {
    final constants = <String, Expression>{};
    for (final unit in index.units.values) {
      for (final member in unit.declarations) {
        if (member is! TopLevelVariableDeclaration) continue;
        for (final variable in member.variables.variables) {
          if (variable.initializer case final Expression initializer?) constants[variable.name.lexeme] = initializer;
        }
      }
    }
    for (final expression in constants.values) {
      final creation = _creation(expression);
      if (creation == null || creation.typeName != 'StyledWidget') continue;
      final arguments = _namedArguments(creation.arguments);
      if (_string(arguments['name']) != name) continue;
      return _GeneratedWidget(
        rawWidget: _string(arguments['fiberWidget']) ?? '',
        style: _string(arguments['style']) ?? '',
        themePart: _themePartOf(_string(arguments['part']) ?? ''),
        unnamed: _string(arguments['widgetGetter']),
        excluded: _strings(arguments['reservedGetters']),
        parameters: <FieldSpec>[
          ..._widgetParameters(arguments['positional'], constants, isPositional: true),
          ..._widgetParameters(arguments['parameters'], constants),
        ],
      );
    }
    return null;
  }

  static String _themePartOf(String baseClass) {
    final name = baseClass.startsWith('Base') ? baseClass.substring(4) : baseClass;
    return name.isEmpty ? name : '${name[0].toLowerCase()}${name.substring(1)}';
  }

  List<FieldSpec> _widgetParameters(Expression? list, Map<String, Expression> constants, {bool isPositional = false}) {
    final fields = <FieldSpec>[];
    void add(AstNode node) {
      switch (node) {
        case SpreadElement(:final expression):
          add(expression);
        case SimpleIdentifier(:final name):
          final constant = constants[name];
          if (constant != null) add(constant);
        case ListLiteral(:final elements):
          elements.forEach(add);
        case final Expression expression when _creation(expression)?.typeName == 'WidgetParameter':
          final arguments = _namedArguments(_creation(expression)!.arguments);
          final type = TypeSpec.parse(_string(arguments['type']) ?? 'dynamic');
          final flag = _string(arguments['flagDefault']);
          final isRequired = arguments['isRequired'];
          fields.add(
            FieldSpec(
              name: _string(arguments['name']) ?? '',
              type: type,
              doc: _firstParagraph(_string(arguments['docs']) ?? ''),
              isRequired: isRequired is BooleanLiteral && isRequired.value,
              isPositional: isPositional,
              defaultValue: flag == null ? null : _defaultOf(flag, type),
            ),
          );
        default:
          break;
      }
    }

    if (list != null) add(list);
    return fields;
  }

  static _Creation? _creation(Expression expression) => switch (expression) {
    InstanceCreationExpression(:final constructorName, :final argumentList) => _Creation(
      constructorName.type.name.lexeme,
      argumentList,
    ),
    MethodInvocation(target: null, :final methodName, :final argumentList) => _Creation(methodName.name, argumentList),
    _ => null,
  };

  static Map<String, Expression> _namedArguments(ArgumentList list) => <String, Expression>{
    for (final argument in list.arguments)
      if (argument is NamedArgument) argument.name.lexeme: argument.argumentExpression,
  };

  static String? _string(Expression? expression) => switch (expression) {
    final StringLiteral literal => literal.stringValue,
    _ => null,
  };

  static List<String> _strings(Expression? expression) => <String>[
    if (expression is ListLiteral)
      for (final element in expression.elements)
        if (element is StringLiteral) ?element.stringValue,
  ];

  static bool _isWidget(TypeSpec type) =>
      type is NamedTypeSpec &&
      (type.name == 'Widget' || (type.name == 'List' && type.arguments.length == 1 && _isWidget(type.arguments.first)));

  static SlotSpec _slotOf(FieldSpec field) => SlotSpec(
    name: field.name,
    doc: field.doc,
    isRequired: field.isRequired && !field.type.isNullable,
    isMultiple: (field.type as NamedTypeSpec).name == 'List',
  );

  List<FieldSpec> _constructorFields(ClassDeclaration node, {required String className}) {
    ConstructorDeclaration? unnamed;
    for (final member in node.body.members) {
      if (member is ConstructorDeclaration && member.name == null) {
        if (unnamed == null || member.factoryKeyword == null) unnamed = member;
      }
    }
    if (unnamed != null) return _parameters(unnamed.parameters, node, className: className);
    return <FieldSpec>[
      for (final member in node.body.members)
        if (member is FieldDeclaration && !member.isStatic)
          for (final variable in member.fields.variables)
            if (!variable.name.lexeme.startsWith('_'))
              FieldSpec(
                name: variable.name.lexeme,
                type: TypeSpec.parse(member.fields.type?.toSource() ?? 'dynamic'),
                doc: docOf(member.documentationComment),
              ),
    ];
  }

  List<FieldSpec> _parameters(FormalParameterList list, ClassDeclaration owner, {required String className}) {
    final types = <String, String>{};
    final docs = <String, String>{};
    for (final member in owner.body.members) {
      if (member is! FieldDeclaration || member.isStatic) continue;
      for (final variable in member.fields.variables) {
        types[variable.name.lexeme] = member.fields.type?.toSource() ?? 'dynamic';
        docs[variable.name.lexeme] = docOf(member.documentationComment);
      }
    }
    final result = <FieldSpec>[];
    for (final parameter in list.parameters) {
      final name = parameter.name?.lexeme ?? '';
      if (name == 'key' || name.startsWith('_')) continue;
      final typeSource = parameter.type?.toSource() ?? types[name];
      if (typeSource == null) {
        faults.add('The parameter $name of $className has no type.');
        continue;
      }
      final type = TypeSpec.parse(typeSource);
      final value = parameter.defaultClause?.value;
      result.add(
        FieldSpec(
          name: name,
          type: type,
          doc: docs[name] ?? '',
          isRequired: parameter.isRequired,
          isPositional: parameter.isPositional,
          defaultValue: value == null ? null : _defaultOf(value.toSource(), type),
        ),
      );
    }
    return result;
  }

  SpecDefault _defaultOf(String source, TypeSpec type) {
    final typeName = type is NamedTypeSpec ? type.name : '';
    if (typeName == 'bool' && (source == 'true' || source == 'false')) return BoolDefault(source == 'true');
    final number = num.tryParse(source);
    if (number != null && const <String>['int', 'double', 'num'].contains(typeName)) return NumberDefault(number);
    final string = RegExp(r"^'([^'\\]*)'$").firstMatch(source);
    if (string != null && typeName == 'String') return StringDefault(string.group(1)!);
    final isEnum = index.single(typeName)?.node is EnumDeclaration || externalEnums.contains(typeName);
    if (source.startsWith('$typeName.') &&
        isEnum &&
        !source.substring(typeName.length + 1).contains(RegExp('[^A-Za-z0-9_]'))) {
      return EnumDefault(source.substring(typeName.length + 1));
    }
    return CodeDefault(source);
  }

  Map<String, _FacetMixin> _facetMixins() {
    final mixins = <String, _FacetMixin>{};
    for (final declarations in index.declarations.values) {
      for (final declaration in declarations) {
        final node = declaration.node;
        if (node is! MixinDeclaration) continue;
        for (final annotation in node.metadata) {
          final argument = annotation.arguments?.arguments.firstOrNull?.argumentExpression;
          if (annotation.name.name != 'FacetMixin' || argument is! PrefixedIdentifier) continue;
          for (final member in node.body.members) {
            if (member is MethodDeclaration && member.isGetter && member.body is EmptyFunctionBody) {
              final className = member.returnType?.toSource().replaceAll('?', '');
              if (className != null) mixins[argument.identifier.name] = _FacetMixin(node.name.lexeme, className);
            }
          }
        }
      }
    }
    return mixins;
  }

  List<PlatformFamily> _families(Expression expression) {
    if (expression is! ListLiteral) return PlatformFamily.values;
    return <PlatformFamily>[
      for (final element in expression.elements)
        if (element is PrefixedIdentifier) ?PlatformFamily.byName(element.identifier.name),
    ];
  }

  EnumDeclaration? _enum(String name) => switch (index.single(name)?.node) {
    final EnumDeclaration node => node,
    _ => null,
  };

  /// The first paragraph of a documentation comment, on one line, or empty when there is none.
  static String docOf(Comment? comment) {
    if (comment == null) return '';
    return _firstParagraph(
      <String>[for (final token in comment.tokens) token.lexeme.replaceFirst(RegExp(r'^///\s?'), '')].join('\n'),
    );
  }

  static String _firstParagraph(String text) {
    final paragraph = <String>[];
    for (final line in text.split('\n')) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('```')) {
        if (paragraph.isNotEmpty) break;
        continue;
      }
      paragraph.add(trimmed);
    }
    return paragraph.join(' ');
  }
}

final class _Creation {
  final String typeName;
  final ArgumentList arguments;

  const _Creation(this.typeName, this.arguments);
}

final class _FacetMixin {
  final String name;
  final String className;

  const _FacetMixin(this.name, this.className);
}

final class _GeneratedWidget {
  final String rawWidget;
  final String style;
  final String themePart;
  final String? unnamed;
  final List<String> excluded;
  final List<FieldSpec> parameters;

  const _GeneratedWidget({
    required this.rawWidget,
    required this.style,
    required this.themePart,
    required this.unnamed,
    required this.excluded,
    required this.parameters,
  });
}
