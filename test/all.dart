// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'all_registry_test.dart' as all_registry_test;
import 'alert_div_builder_test.dart' as alert_div_builder_test;
import 'alert_syntax_test.dart' as alert_syntax_test;
import 'blockquote_test.dart' as blockquote_test;
import 'context_menu_builder_test.dart' as context_menu_builder_test;
import 'crash_regression_test.dart' as crash_regression_test;
import 'custom_syntax_test.dart' as custome_syntax_test;
import 'dark_theme_link_test.dart' as dark_theme_link_test;
import 'emphasis_test.dart' as emphasis_test;
import 'footnote_test.dart' as footnote_test;
import 'force_strut_height_test.dart' as force_strut_height_test;
import 'header_test.dart' as header_test;
import 'horizontal_rule_test.dart' as horizontal_rule_test;
import 'html_test.dart' as html_test;
import 'image_test.dart' as image_test;
import 'inline_widget_test.dart' as inline_widget_test;
import 'line_break_test.dart' as line_break_test;
import 'link_test.dart' as link_test;
import 'list_test.dart' as list_test;
import 'markdown_body_shrink_wrap_test.dart' as markdown_body_shrink_wrap_test;
import 'material_ui_localizations_test.dart' as material_ui_localizations_test;
import 'material_ui_test.dart' as material_ui_test;
import 'material_ui_widgets_test.dart' as material_ui_widgets_test;
import 'padding_test.dart' as padding_test;
import 'paragraph_direction_test.dart' as paragraph_direction_test;
import 'render_golden_test.dart' as render_golden_test;
import 'scrollable_test.dart' as scrollable_test;
import 'selection_area_compatibility_test.dart' as selection_area_test;
import 'selection_area_test.dart' as selection_area_copy_test;
import 'strut_style_test.dart' as strut_style_test;
import 'style_sheet_test.dart' as style_sheet_test;
import 'table_test.dart' as table_test;
import 'text_alignment_test.dart' as text_alignment_test;
import 'text_scaler_test.dart' as text_scaler;
import 'text_test.dart' as text_test;
import 'theme_family_test.dart' as theme_family_test;
import 'uri_test.dart' as uri_test;
import 'visit_element_after_test.dart' as visit_element_after_test;
import 'wrap_block_widget_test.dart' as wrap_block_widget_test;

void main() {
  all_registry_test.defineTests();
  alert_syntax_test.defineTests();
  blockquote_test.defineTests();
  context_menu_builder_test.defineTests();
  crash_regression_test.defineTests();
  custome_syntax_test.defineTests();
  dark_theme_link_test.defineTests();
  emphasis_test.defineTests();
  footnote_test.defineTests();
  force_strut_height_test.defineTests();
  header_test.defineTests();
  horizontal_rule_test.defineTests();
  html_test.defineTests();
  image_test.defineTests();
  inline_widget_test.defineTests();
  line_break_test.defineTests();
  link_test.defineTests();
  list_test.defineTests();
  markdown_body_shrink_wrap_test.defineTests();
  material_ui_localizations_test.defineTests();
  material_ui_test.defineTests();
  material_ui_widgets_test.defineTests();
  padding_test.defineTests();
  paragraph_direction_test.defineTests();
  render_golden_test.defineTests();
  scrollable_test.defineTests();
  selection_area_test.defineTests();
  selection_area_copy_test.defineTests();
  strut_style_test.defineTests();
  style_sheet_test.defineTests();
  table_test.defineTests();
  text_test.defineTests();
  text_alignment_test.defineTests();
  text_scaler.defineTests();
  theme_family_test.defineTests();
  uri_test.defineTests();
  visit_element_after_test.defineTests();
  wrap_block_widget_test.defineTests();
  // Keep last: registers a block builder for `'div'`, which permanently mutates
  // the global `_kBlockTags` list in `MarkdownBuilder` for the rest of the isolate.
  alert_div_builder_test.defineTests();
}
