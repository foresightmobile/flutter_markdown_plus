// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:material_ui/material_ui.dart' as mui;

import '../flutter_markdown_plus.dart';
import '_functions_io.dart' if (dart.library.js_interop) '_functions_web.dart';
import 'theme_family.dart';

/// Signature for callbacks used by [MarkdownWidget] when
/// [MarkdownWidget.selectable] is set to true and the user changes selection.
///
/// The callback will return the entire block of text available for selection,
/// along with the current [selection] and the [cause] of the selection change.
/// This is a wrapper of [SelectionChangedCallback] with additional context
/// [text] for the caller to process.
///
/// Used by [MarkdownWidget.onSelectionChanged]
typedef MarkdownOnSelectionChangedCallback = void Function(
  String? text,
  TextSelection selection,
  SelectionChangedCause? cause,
);

/// Signature for callbacks used by [MarkdownWidget] when the user taps a link.
/// The callback will return the link text, destination, and title from the
/// Markdown link tag in the document.
///
/// Used by [MarkdownWidget.onTapLink].
typedef MarkdownTapLinkCallback = void Function(String text, String? href, String title);

/// Selects the base direction of an assembled prose paragraph.
///
/// The span contains the renderer's existing text, styles and link recognizers.
/// Use its visible text to classify direction, without changing the span. For
/// example, use `span.toPlainText(includeSemanticsLabels: false)` with the
/// application's direction policy. Non-text widgets are excluded; inline
/// [WidgetSpan]s appear as U+FFFC (`\uFFFC`).
/// Return null to inherit the surrounding [Directionality].
typedef MarkdownParagraphDirectionBuilder = TextDirection? Function(InlineSpan span);

/// Signature for custom image widget.
///
/// Used by [MarkdownWidget.imageBuilder]
typedef MarkdownImageBuilder = Widget Function(Uri uri, String? title, String? alt);

/// Signature for custom checkbox widget.
///
/// Used by [MarkdownWidget.checkboxBuilder]
typedef MarkdownCheckboxBuilder = Widget Function(bool value);

/// Signature for custom bullet widget.
///
/// Used by [MarkdownWidget.bulletBuilder]
typedef MarkdownBulletBuilder = Widget Function(MarkdownBulletParameters parameters);

/// An parameters of [MarkdownBulletBuilder].
///
/// Used by [MarkdownWidget.bulletBuilder]
class MarkdownBulletParameters {
  /// Creates a new instance of [MarkdownBulletParameters].
  const MarkdownBulletParameters({required this.index, required this.style, required this.nestLevel});

  /// The index of the bullet on that nesting level.
  final int index;

  /// The style of the bullet.
  final BulletStyle style;

  /// The nest level of the bullet.
  final int nestLevel;
}

/// Enumeration sent to the user when calling [MarkdownBulletBuilder]
///
/// Use this to differentiate the bullet styling when building your own.
enum BulletStyle {
  /// An ordered list.
  orderedList,

  /// An unordered list.
  unorderedList,
}

/// Creates a format [TextSpan] given a string.
///
/// Used by [MarkdownWidget] to highlight the contents of `pre` elements.
abstract class SyntaxHighlighter {
  // ignore: one_member_abstracts
  /// Returns the formatted [TextSpan] for the given string.
  TextSpan format(String source);
}

/// An interface for an element builder.
abstract class MarkdownElementBuilder {
  /// For block syntax has to return true.
  ///
  /// By default returns false.
  bool isBlockElement() => false;

  /// Called when an Element has been reached, before its children have been
  /// visited.
  void visitElementBefore(md.Element element) {}

  /// Called when a text node has been reached.
  ///
  /// If [MarkdownWidget.styleSheet] has a style of this tag, will passing
  /// to [preferredStyle].
  ///
  /// If you needn't build a widget, return null; the text is then rendered
  /// with the default text rendering for its block.
  Widget? visitText(md.Text text, TextStyle? preferredStyle) => null;

  /// Called when an Element has been reached, after its children have been
  /// visited.
  ///
  /// If [MarkdownWidget.styleSheet] has a style with this tag, it will be
  /// passed as [preferredStyle].
  ///
  /// If parent element has [TextStyle] set, it will be passed as
  /// [parentStyle].
  ///
  /// If a widget build isn't needed, return null.
  ///
  /// See also [wrapBlockWidget], which wraps the block widget (either the
  /// default rendering or the replacement returned here) without replacing it.
  Widget? visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    return visitElementAfter(element, preferredStyle);
  }

  /// Called after a block element's widget has been built, allowing it to be
  /// wrapped without replacing the default rendering.
  ///
  /// For most block elements, [child] is the default rendering (including inline
  /// formatting and `paddingBuilders` padding) or, if
  /// [visitElementAfterWithContext] returned a non-null widget, that
  /// replacement widget.
  ///
  /// Special cases:
  ///
  ///  * `li`, `blockquote`, and `pre`: [child] already includes the block
  ///    wrapper or decoration (`Row` bullet, `DecoratedBox`, or `Container`)
  ///    around any widget returned by [visitElementAfterWithContext].
  ///  * `table`: [visitElementAfterWithContext] replacements are ignored for
  ///    tables, so [child] is always the default rendered table.
  ///  * `thead`, `tbody`, and `tr`: the table widget is built directly from
  ///    table cells (`th`/`td`), so any wrapper returned for these tags is
  ///    discarded; wrap `'table'` instead.
  ///
  /// Return `null` or [child] to keep the block widget unchanged. Not called
  /// for inline elements.
  ///
  /// See also:
  ///
  ///  * [visitElementAfterWithContext], which replaces the element's default
  ///    rendering before [wrapBlockWidget] is called.
  Widget? wrapBlockWidget(BuildContext context, md.Element element, Widget child) => child;

  /// Called when an Element has been reached, after its children have been
  /// visited.
  ///
  /// If [MarkdownWidget.styleSheet] has a style of this tag, will passing
  /// to [preferredStyle].
  ///
  /// If you needn't build a widget, return null.
  @Deprecated('Use visitElementAfterWithContext() instead.')
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) => null;
}

/// Enum to specify which theme being used when creating [MarkdownStyleSheet]
///
/// [material] - create MarkdownStyleSheet based on MaterialTheme
/// [cupertino] - create MarkdownStyleSheet based on CupertinoTheme
/// [platform] - create MarkdownStyleSheet based on the Platform where the
/// is running on. Material on Android and Cupertino on iOS
enum MarkdownStyleSheetBaseTheme {
  /// Creates a MarkdownStyleSheet based on MaterialTheme.
  material,

  /// Creates a MarkdownStyleSheet based on CupertinoTheme.
  cupertino,

  /// Creates a MarkdownStyleSheet whose theme is based on the current platform.
  platform,
}

/// Enumeration of alignment strategies for the cross axis of list items.
enum MarkdownListItemCrossAxisAlignment {
  /// Uses [CrossAxisAlignment.baseline] for the row the bullet and the list
  /// item are placed in.
  ///
  /// This alignment will ensure that the bullet always lines up with
  /// the list text on the baseline.
  ///
  /// However, note that this alignment does not support intrinsic height
  /// measurements because [RenderFlex] does not support it for
  /// [CrossAxisAlignment.baseline], which can cause layout errors inside
  /// widgets such as [IntrinsicHeight] or dialogs that query intrinsic sizing.
  ///
  /// See also:
  /// * [start], which allows for intrinsic height measurements.
  baseline,

  /// Uses [CrossAxisAlignment.start] for the row the bullet and the list item
  /// are placed in.
  ///
  /// This alignment will ensure that intrinsic height measurements work.
  ///
  /// However, note that this alignment might not line up the bullet with the
  /// list text in the way you would expect when list items start with
  /// headings, larger text, or tall inline widgets.
  ///
  /// See also:
  /// * [baseline], which will position the bullet and list item on the
  ///   baseline.
  start,
}

/// A base class for widgets that parse and display Markdown.
///
/// Supports all standard Markdown from the original
/// [Markdown specification](https://github.github.com/gfm/).
///
/// See also:
///
///  * [Markdown], which is a scrolling container of Markdown.
///  * [MarkdownBody], which is a non-scrolling container of Markdown.
///  * <https://github.github.com/gfm/>
abstract class MarkdownWidget extends StatefulWidget {
  /// Creates a widget that parses and displays Markdown.
  ///
  /// The [data] argument must not be null.
  const MarkdownWidget({
    super.key,
    required this.data,
    this.selectable = false,
    this.styleSheet,
    this.styleSheetTheme = MarkdownStyleSheetBaseTheme.material,
    this.syntaxHighlighter,
    this.onSelectionChanged,
    this.onTapLink,
    this.onTapText,
    this.paragraphDirectionBuilder,
    this.forceStrutHeight = true,
    this.contextMenuBuilder = _defaultContextMenuBuilder,
    this.imageDirectory,
    this.blockSyntaxes,
    this.inlineSyntaxes,
    this.extensionSet,
    this.imageBuilder,
    this.checkboxBuilder,
    this.bulletBuilder,
    this.builders = const <String, MarkdownElementBuilder>{},
    this.paddingBuilders = const <String, MarkdownPaddingBuilder>{},
    this.fitContent = false,
    this.listItemCrossAxisAlignment = MarkdownListItemCrossAxisAlignment.baseline,
    this.softLineBreak = false,
    this.joinSelectedBlocks = true,
  });

  /// The Markdown to display.
  final String data;

  /// If true, the text is selectable.
  ///
  /// Defaults to false.
  final bool selectable;

  /// The styles to use when displaying the Markdown.
  ///
  /// If null, the styles are inferred from the current [Theme].
  final MarkdownStyleSheet? styleSheet;

  /// Setting to specify base theme for MarkdownStyleSheet
  ///
  /// Default to [MarkdownStyleSheetBaseTheme.material]
  final MarkdownStyleSheetBaseTheme? styleSheetTheme;

  /// The syntax highlighter used to color text in `pre` elements.
  ///
  /// If null, the [MarkdownStyleSheet.code] style is used for `pre` elements.
  final SyntaxHighlighter? syntaxHighlighter;

  /// Called when the user taps a link.
  final MarkdownTapLinkCallback? onTapLink;

  /// Called when the user changes selection when [selectable] is set to true.
  final MarkdownOnSelectionChangedCallback? onSelectionChanged;

  /// Default tap handler used when [selectable] is set to true
  final VoidCallback? onTapText;

  /// Optionally selects direction independently for each prose paragraph.
  ///
  /// Includes paragraphs inside lists and blockquotes, and anonymous prose in
  /// tight list items. Applies to both selectable and non-selectable text.
  /// Headings, fenced code, tables and list markers retain their normal direction.
  /// Spans and inline widgets are rendered unchanged. Non-text widgets are
  /// excluded from the callback's text; inline [WidgetSpan]s appear as U+FFFC
  /// (`\uFFFC`), and text segments around a non-text widget share one direction.
  /// If omitted, or if it returns null, existing inherited behavior is unchanged.
  ///
  /// [MarkdownBody] defaults to `fitContent: true`, so short RTL paragraphs
  /// need `fitContent: false` to align to the physical right inside an LTR
  /// container.
  ///
  /// `didUpdateWidget` compares this callback by identity, so passing a new
  /// inline closure in `build()` re-parses the Markdown and clears any active
  /// text selection on every rebuild. Pass a top-level/static function or a
  /// stored callback field instead.
  final MarkdownParagraphDirectionBuilder? paragraphDirectionBuilder;

  /// Whether the strut height is forced onto every line of a text block.
  ///
  /// Defaults to true, which keeps a consistent line height within each block
  /// so mixed font weights no longer shift it. Set to false to let lines grow
  /// to their natural height; the [StrutStyle] is still applied as a minimum.
  ///
  /// The strut is never forced for a block containing a [WidgetSpan], which
  /// may be taller than the strut and must be able to expand its line.
  ///
  /// Changing this re-parses the Markdown.
  final bool forceStrutHeight;

  /// Builds the text selection toolbar when [selectable] is set to true.
  ///
  /// Defaults to the platform-adaptive Flutter text selection toolbar. It comes
  /// from `package:material_ui` or the legacy `flutter/material.dart` library,
  /// whichever the app provides localizations for. When the app provides both,
  /// the app's theme decides. Set this to null to suppress the text selection
  /// context menu.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  static Widget _defaultContextMenuBuilder(BuildContext context, EditableTextState editableTextState) {
    if (usesMaterialUiLocalizations(context)) {
      return mui.AdaptiveTextSelectionToolbar.editableText(editableTextState: editableTextState);
    }
    return AdaptiveTextSelectionToolbar.editableText(editableTextState: editableTextState);
  }

  /// The base directory holding images referenced by Img tags with local or network file paths.
  final String? imageDirectory;

  /// Collection of custom block syntax types to be used parsing the Markdown data.
  final List<md.BlockSyntax>? blockSyntaxes;

  /// Collection of custom inline syntax types to be used parsing the Markdown data.
  final List<md.InlineSyntax>? inlineSyntaxes;

  /// Markdown syntax extension set
  ///
  /// Defaults to [md.ExtensionSet.gitHubFlavored]
  final md.ExtensionSet? extensionSet;

  /// Call when build an image widget.
  final MarkdownImageBuilder? imageBuilder;

  /// Call when build a checkbox widget.
  final MarkdownCheckboxBuilder? checkboxBuilder;

  /// Called when building a bullet
  final MarkdownBulletBuilder? bulletBuilder;

  /// Render certain tags, usually used with [extensionSet]
  ///
  /// For example, we will add support for `sub` tag:
  ///
  /// ```dart
  /// builders: {
  ///   'sub': SubscriptBuilder(),
  /// }
  /// ```
  ///
  /// The `SubscriptBuilder` is a subclass of [MarkdownElementBuilder].
  final Map<String, MarkdownElementBuilder> builders;

  /// Add padding for different tags (use only for block elements and img)
  ///
  /// For example, we will add padding for `img` tag:
  ///
  /// ```dart
  /// paddingBuilders: {
  ///   'img': ImgPaddingBuilder(),
  /// }
  /// ```
  ///
  /// The `ImgPaddingBuilder` is a subclass of [MarkdownPaddingBuilder].
  final Map<String, MarkdownPaddingBuilder> paddingBuilders;

  /// Whether to allow the widget to fit the child content.
  final bool fitContent;

  /// Controls the cross axis alignment for the bullet and list item content
  /// in lists.
  ///
  /// Defaults to [MarkdownListItemCrossAxisAlignment.baseline], which
  /// does not allow for intrinsic height measurements.
  final MarkdownListItemCrossAxisAlignment listItemCrossAxisAlignment;

  /// The soft line break is used to identify the spaces at the end of aline of
  /// text and the leading spaces in the immediately following the line of text.
  ///
  /// Default these spaces are removed in accordance with the Markdown
  /// specification on soft line breaks when lines of text are joined.
  final bool softLineBreak;

  /// Whether multi-block selections inside an ancestor [SelectionArea] insert
  /// whitespace/newline separators between blocks on copy.
  ///
  /// Defaults to true. Has an effect when [selectable] is false and an
  /// enclosing [SelectionArea] or [SelectionRegistrar] is present.
  ///
  /// For scrolling [Markdown] (`noScroll: false`), Flutter's [Scrollable]
  /// manages selection with its internal delegate to preserve lazy viewport
  /// building, so separator joining applies to [MarkdownBody] and
  /// `Markdown(noScroll: true)`. Set to false to restore raw [SelectionArea]
  /// concatenation without wrapping the widget tree in a [SelectionContainer].
  final bool joinSelectedBlocks;

  /// Subclasses should override this function to display the given children,
  /// which are the parsed representation of [data].
  @protected
  Widget build(BuildContext context, List<Widget>? children);

  @override
  State<MarkdownWidget> createState() => _MarkdownWidgetState();
}

class _MarkdownWidgetState extends State<MarkdownWidget> implements MarkdownBuilderDelegate {
  List<Widget>? _children;
  final List<GestureRecognizer> _recognizers = <GestureRecognizer>[];

  @override
  void didChangeDependencies() {
    _parseMarkdown();
    super.didChangeDependencies();
  }

  @override
  void didUpdateWidget(MarkdownWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data != oldWidget.data ||
        widget.styleSheet != oldWidget.styleSheet ||
        widget.paragraphDirectionBuilder != oldWidget.paragraphDirectionBuilder ||
        widget.forceStrutHeight != oldWidget.forceStrutHeight ||
        widget.joinSelectedBlocks != oldWidget.joinSelectedBlocks) {
      _parseMarkdown();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _parseMarkdown() {
    final MarkdownStyleSheet fallbackStyleSheet = kFallbackStyle(context, widget.styleSheetTheme);
    final MarkdownStyleSheet styleSheet = fallbackStyleSheet.merge(widget.styleSheet);

    _disposeRecognizers();

    final md.Document document = md.Document(
      blockSyntaxes: widget.blockSyntaxes,
      inlineSyntaxes: widget.inlineSyntaxes,
      extensionSet: widget.extensionSet ?? md.ExtensionSet.gitHubFlavored,
      encodeHtml: false,
    );

    // Parse the source Markdown data into nodes of an Abstract Syntax Tree.
    final List<String> lines = const LineSplitter().convert(widget.data);
    final List<md.Node> astNodes = document.parseLines(lines);

    // Configure a Markdown widget builder to traverse the AST nodes and
    // create a widget tree based on the elements.
    final MarkdownBuilder builder = MarkdownBuilder(
      delegate: this,
      selectable: widget.selectable,
      styleSheet: styleSheet,
      imageDirectory: widget.imageDirectory,
      imageBuilder: widget.imageBuilder,
      checkboxBuilder: widget.checkboxBuilder,
      bulletBuilder: widget.bulletBuilder,
      builders: widget.builders,
      paddingBuilders: widget.paddingBuilders,
      fitContent: widget.fitContent,
      listItemCrossAxisAlignment: widget.listItemCrossAxisAlignment,
      onSelectionChanged: widget.onSelectionChanged,
      onTapText: widget.onTapText,
      paragraphDirectionBuilder: widget.paragraphDirectionBuilder,
      forceStrutHeight: widget.forceStrutHeight,
      contextMenuBuilder: widget.contextMenuBuilder,
      softLineBreak: widget.softLineBreak,
    );

    _children = builder.build(astNodes);
  }

  void _disposeRecognizers() {
    if (_recognizers.isEmpty) {
      return;
    }
    final List<GestureRecognizer> localRecognizers = List<GestureRecognizer>.from(_recognizers);
    _recognizers.clear();
    for (final GestureRecognizer recognizer in localRecognizers) {
      recognizer.dispose();
    }
  }

  @override
  GestureRecognizer createLink(String text, String? href, String title) {
    final TapGestureRecognizer recognizer = TapGestureRecognizer()
      ..onTap = () {
        if (widget.onTapLink != null) {
          widget.onTapLink!(text, href, title);
        }
      };
    _recognizers.add(recognizer);
    return recognizer;
  }

  @override
  TextSpan formatText(MarkdownStyleSheet styleSheet, String code) {
    code = code.replaceAll(RegExp(r'\n$'), '');
    if (widget.syntaxHighlighter != null) {
      return widget.syntaxHighlighter!.format(code);
    }
    return TextSpan(style: styleSheet.code, text: code);
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = widget.build(context, _children);
    final bool shouldWrapRoot =
        !widget.selectable &&
        widget.joinSelectedBlocks &&
        (widget is! Markdown || (widget as Markdown).noScroll) &&
        SelectionContainer.maybeOf(context) != null;
    if (shouldWrapRoot) {
      return _MarkdownSelectionContainer(child: content);
    }
    return content;
  }
}

/// A non-scrolling widget that parses and displays Markdown.
///
/// Supports all GitHub Flavored Markdown from the
/// [specification](https://github.github.com/gfm/).
///
/// See also:
///
///  * [Markdown], which is a scrolling container of Markdown.
///  * <https://github.github.com/gfm/>
class MarkdownBody extends MarkdownWidget {
  /// Creates a non-scrolling widget that parses and displays Markdown.
  const MarkdownBody({
    super.key,
    required super.data,
    super.selectable,
    super.styleSheet,
    super.styleSheetTheme = null,
    super.syntaxHighlighter,
    super.onSelectionChanged,
    super.onTapLink,
    super.onTapText,
    super.paragraphDirectionBuilder,
    super.forceStrutHeight,
    super.contextMenuBuilder,
    super.imageDirectory,
    super.blockSyntaxes,
    super.inlineSyntaxes,
    super.extensionSet,
    super.imageBuilder,
    super.checkboxBuilder,
    super.bulletBuilder,
    super.builders,
    super.paddingBuilders,
    super.listItemCrossAxisAlignment,
    this.shrinkWrap = true,
    super.fitContent = true,
    super.softLineBreak,
    super.joinSelectedBlocks,
  });

  /// If [shrinkWrap] is `true`, [MarkdownBody] will take the minimum height
  /// that wraps its content. Otherwise, [MarkdownBody] will expand to the
  /// maximum allowed height.
  final bool shrinkWrap;

  @override
  Widget build(BuildContext context, List<Widget>? children) {
    if (children!.length == 1 && shrinkWrap) {
      return children.single;
    }
    return Column(
      mainAxisSize: shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: fitContent ? CrossAxisAlignment.start : CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// A scrolling widget that parses and displays Markdown.
///
/// Supports all GitHub Flavored Markdown from the
/// [specification](https://github.github.com/gfm/).
///
/// See also:
///
///  * [MarkdownBody], which is a non-scrolling container of Markdown.
///  * <https://github.github.com/gfm/>
class Markdown extends MarkdownWidget {
  /// Creates a scrolling widget that parses and displays Markdown.
  const Markdown({
    super.key,
    required super.data,
    super.selectable,
    super.styleSheet,
    super.styleSheetTheme = null,
    super.syntaxHighlighter,
    super.onSelectionChanged,
    super.onTapLink,
    super.onTapText,
    super.paragraphDirectionBuilder,
    super.forceStrutHeight,
    super.contextMenuBuilder,
    super.imageDirectory,
    super.blockSyntaxes,
    super.inlineSyntaxes,
    super.extensionSet,
    super.imageBuilder,
    super.checkboxBuilder,
    super.bulletBuilder,
    super.builders,
    super.paddingBuilders,
    super.listItemCrossAxisAlignment,
    this.padding = const EdgeInsets.all(16.0),
    this.controller,
    this.physics,
    this.shrinkWrap = false,
    this.noScroll = false,
    super.softLineBreak,
    super.joinSelectedBlocks,
  });

  /// The amount of space by which to inset the children.
  final EdgeInsets padding;

  /// An object that can be used to control the position to which this scroll view is scrolled.
  ///
  /// See also: [ScrollView.controller]
  final ScrollController? controller;

  /// How the scroll view should respond to user input.
  ///
  /// See also: [ScrollView.physics]
  final ScrollPhysics? physics;

  /// Whether the extent of the scroll view in the scroll direction should be
  /// determined by the contents being viewed.
  ///
  /// See also: [ScrollView.shrinkWrap]
  final bool shrinkWrap;

  /// If true, the markdown is rendered in a non-scrolling [Column] instead of
  /// a scrolling [ListView]. Use this when the widget is already inside a
  /// scrolling parent.
  final bool noScroll;

  @override
  Widget build(BuildContext context, List<Widget>? children) {
    if (noScroll) {
      final List<Widget> childrenWithPadding = <Widget>[];
      for (final Widget child in children ?? <Widget>[]) {
        childrenWithPadding.add(Padding(padding: padding, child: child));
      }
      return Column(children: childrenWithPadding);
    }
    return ListView(
      padding: padding,
      controller: controller,
      physics: physics,
      shrinkWrap: shrinkWrap,
      children: children!,
    );
  }
}

/// Parse [task list items](https://github.github.com/gfm/#task-list-items-extension-).
///
/// This class is no longer used as Markdown now supports checkbox syntax natively.
@Deprecated('Use [OrderedListWithCheckBoxSyntax] or [UnorderedListWithCheckBoxSyntax]')
class TaskListSyntax extends md.InlineSyntax {
  /// Creates a new instance.
  @Deprecated('Use [OrderedListWithCheckBoxSyntax] or [UnorderedListWithCheckBoxSyntax]')
  TaskListSyntax() : super(_pattern);

  static const String _pattern = r'^ *\[([ xX])\] +';

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final md.Element el = md.Element.withTag('input');
    el.attributes['type'] = 'checkbox';
    el.attributes['disabled'] = 'true';
    el.attributes['checked'] = '${match[1]!.trim().isNotEmpty}';
    parser.addNode(el);
    return true;
  }
}

/// An interface for an padding builder for element.
abstract class MarkdownPaddingBuilder {
  /// Called when an Element has been reached, before its children have been
  /// visited.
  void visitElementBefore(md.Element element) {}

  /// Called when a widget node has been rendering and need tag padding.
  EdgeInsets getPadding() => EdgeInsets.zero;
}

class _MarkdownSelectionContainer extends StatefulWidget {
  const _MarkdownSelectionContainer({required this.child});

  final Widget child;

  @override
  State<_MarkdownSelectionContainer> createState() => _MarkdownSelectionContainerState();
}

class _MarkdownSelectionContainerState extends State<_MarkdownSelectionContainer> {
  final _NewlineJoiningSelectionDelegate _delegate = _NewlineJoiningSelectionDelegate();

  @override
  void dispose() {
    _delegate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionContainer(delegate: _delegate, child: widget.child);
  }
}

class _NewlineJoiningSelectionDelegate extends StaticSelectionContainerDelegate {
  static bool _startsWithWhitespace(String text) {
    if (text.isEmpty) {
      return false;
    }
    final int unit = text.codeUnitAt(0);
    return unit == 0x20 || unit == 0x09 || unit == 0x0A || unit == 0x0D;
  }

  @override
  SelectedContent? getSelectedContent() {
    final List<({Selectable selectable, SelectedContent content})> parts =
        <({Selectable selectable, SelectedContent content})>[
          for (final Selectable selectable in selectables)
            if (selectable.getSelectedContent() case final SelectedContent content)
              (selectable: selectable, content: content),
        ];
    if (parts.isEmpty) {
      return null;
    }

    final StringBuffer buffer = StringBuffer();
    Rect? previousRect;
    bool hasNonEmptyContent = false;
    bool endsWithNewline = false;
    bool endsWithSpace = false;

    for (final ({Selectable selectable, SelectedContent content}) part in parts) {
      final String text = part.content.plainText;
      if (text.isEmpty) {
        continue;
      }

      Rect? firstRect;
      Rect? lastRect;
      final List<Rect> boxes = part.selectable.boundingBoxes;
      if (boxes.isNotEmpty) {
        final Matrix4 transform = part.selectable.getTransformTo(null);
        firstRect = MatrixUtils.transformRect(transform, boxes.first);
        lastRect = MatrixUtils.transformRect(transform, boxes.last);
      }

      if (hasNonEmptyContent && previousRect != null && firstRect != null) {
        final double minLineHeight = math.min(previousRect.height, firstRect.height);
        final double lineOverlapTolerance = (minLineHeight * 0.2).clamp(2.0, 8.0);
        final double paragraphGapThreshold = (minLineHeight * 0.25).clamp(4.0, 6.0);

        if (firstRect.top >= previousRect.bottom - lineOverlapTolerance) {
          if (!endsWithNewline && !text.startsWith('\n')) {
            final double verticalGap = firstRect.top - previousRect.bottom;
            buffer.write(verticalGap > paragraphGapThreshold ? '\n\n' : '\n');
          }
        } else {
          final double horizontalTolerance = math.max(1.0, minLineHeight * 0.05);
          final bool horizontallyAdjacent =
              firstRect.left > previousRect.right - horizontalTolerance ||
              previousRect.left > firstRect.right - horizontalTolerance;
          if (horizontallyAdjacent && !endsWithSpace && !endsWithNewline && !_startsWithWhitespace(text)) {
            buffer.write(' ');
          }
        }
      }

      buffer.write(text);
      hasNonEmptyContent = true;
      final int lastUnit = text.codeUnitAt(text.length - 1);
      endsWithNewline = lastUnit == 0x0A || lastUnit == 0x0D;
      endsWithSpace = lastUnit == 0x20 || lastUnit == 0x09;
      if (lastRect != null) {
        previousRect = lastRect;
      }
    }

    return SelectedContent(plainText: buffer.toString());
  }
}
