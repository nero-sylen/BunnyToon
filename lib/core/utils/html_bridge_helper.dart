import 'dart:convert';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

class HtmlBridgeHelper {
  HtmlBridgeHelper._();

  /// Dipanggil dari QuickJS lewat `globalThis.__htmlSelect(html, selector)`.
  static String selectToJson(String rawHtml, String selector) {
    try {
      final dom.Document doc = html_parser.parse(rawHtml);
      final List<dom.Element> nodes = doc.querySelectorAll(selector);
      final List> result = nodes.map((dom.Element el) {
        final Map<String, String> attrs = <String, String>{};
        el.attributes.forEach((Object key, String value) {
          attrs[key.toString()] = value;
        });

        // Kalau elemen <a> atau container punya <img>, ambil data-src/src/alt ke attrs biar JS gampang baca.
        if (!attrs.containsKey('src') && !attrs.containsKey('data-src')) {
          final dom.Element? img = el.querySelector('img');
          if (img != null) {
            final String? dataSrc = img.attributes['data-src'];
            final String? src = img.attributes['src'];
            final String? alt = img.attributes['alt'];
            if (dataSrc != null && dataSrc.isNotEmpty) attrs['data-src'] = dataSrc;
            if (src != null && src.isNotEmpty) attrs['src'] = src;
            if (alt != null && alt.isNotEmpty && !attrs.containsKey('alt')) {
              attrs['alt'] = alt;
            }
          }
        }

        return <String, dynamic>{
          'text': el.text.replaceAll(RegExp(r'\s+'), ' ').trim(),
          'html': el.innerHtml,
          'attrs': attrs,
        };
      }).toList();

      return jsonEncode(result);
    } catch (e) {
      return jsonEncode(>[]);
    }
  }
}
