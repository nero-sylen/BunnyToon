/**
 * BunnyToon Plugin: NovelToon
 * Kontrak seragam QuickJS — menggunakan globalThis.__httpGet & globalThis.__htmlSelect
 */
(function () {
  'use strict';

  var BASE = 'https://noveltoon.mobi';
  var UA = 'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/161.0.0.0 Mobile Safari/537.36';

  function clean(s) {
    return String(s || '').replace(/\s+/g, ' ').trim();
  }

  function httpGetHtml(url) {
    var raw = globalThis.__httpGet(url, JSON.stringify({
      'user-agent': UA,
      'accept': 'text/html',
      'accept-language': 'id-ID,id;q=0.9,en;q=0.7',
      'referer': BASE + '/'
    }));
    var res = JSON.parse(raw);
    if (res.status !== 200) {
      throw new Error('NovelToon HTTP ' + res.status);
    }
    return res.body;
  }

  function select(html, selector) {
    var raw = globalThis.__htmlSelect(html, selector);
    return JSON.parse(raw);
  }

  function fullUrl(href) {
    if (!href) return '';
    if (href.indexOf('http://') === 0 || href.indexOf('https://') === 0) return href;
    if (href.indexOf('//') === 0) return 'https:' + href;
    return BASE + (href.indexOf('/') === 0 ? href : '/' + href);
  }

  function parseIdFromUrl(u) {
    var m = String(u || '').match(/content_id=(\d+)/) || String(u || '').match(/\/detail\/(\d+)/);
    return m ? m[1] : String(u || '');
  }

  function parseEpisodeJson(html) {
    var m = String(html || '').match(/data = JSON\.parse\('((?:\\.|[^'\\])*)'\)/);
    if (!m) throw new Error('Daftar episode NovelToon tidak ditemukan');
    var unescaped = m[1].replace(/\\(u[0-9a-fA-F]{4}|x[0-9a-fA-F]{2}|[\s\S])/g, function (_, c) {
      if (c.length > 1) return String.fromCharCode(parseInt(c.slice(1), 16));
      if (c === 'n') return '\n';
      if (c === 'r') return '\r';
      if (c === 't') return '\t';
      return c;
    });
    return JSON.parse(unescaped);
  }

  var Plugin = {
    getMeta: function () {
      return {
        id: 'noveltoon',
        name: 'NovelToon',
        language: 'id',
        supportsSearch: true,
        supportsPagination: true,
        note: 'Scraping HTML publik NovelToon Indonesia via Jsoup/html bridge Dart.'
      };
    },

    getHome: function () {
      var html = httpGetHtml(BASE + '/id');
      var cards = select(html, '.container-list a, .like-content-item, .new-content-item, .top-content-item');
      var seen = {};
      var items = [];
      for (var i = 0; i < cards.length; i++) {
        var el = cards[i];
        var href = el.attrs && el.attrs.href ? fullUrl(el.attrs.href) : '';
        if (!href || seen[href] || href.indexOf('/id/') === -1) continue;
        var title = clean(el.attrs && (el.attrs.title || el.attrs.alt) || el.text);
        if (!title || title.length < 2) continue;
        seen[href] = true;
        items.push({
          sourceId: 'noveltoon',
          id: parseIdFromUrl(href),
          title: title,
          author: '',
          cover: (el.attrs && (el.attrs['data-src'] || el.attrs.src)) || '',
          synopsis: '',
          genres: [],
          totalChapters: 0,
          reads: null,
          status: 'Ongoing',
          rating: null,
          url: href
        });
        if (items.length >= 24) break;
      }
      return {
        featured: items.slice(0, 5),
        items: items,
        tags: ['Semua', 'Romantis', 'Fantasi', 'Aksi', 'Horor', 'Misteri', 'Komedi'],
        hasNext: true
      };
    },

    getCatalog: function (params) {
      var p = params || {};
      var page = Math.max(1, parseInt(p.page || '1', 10) || 1);
      var url = BASE + '/id/genre/2/0/0?page=' + page;
      var html = httpGetHtml(url);
      var boxes = select(html, 'a.genre-item-box');
      var items = [];
      for (var i = 0; i < boxes.length; i++) {
        var b = boxes[i];
        var href = fullUrl(b.attrs && b.attrs.href);
        if (!href) continue;
        items.push({
          sourceId: 'noveltoon',
          id: parseIdFromUrl(href),
          title: clean(b.text),
          author: '',
          cover: '',
          synopsis: '',
          genres: [],
          totalChapters: 0,
          reads: null,
          status: 'Ongoing',
          rating: null,
          url: href
        });
      }
      return {
        items: items,
        tags: ['Semua', 'Romantis', 'Fantasi', 'Aksi', 'Horor', 'Misteri', 'Komedi'],
        page: page,
        hasNext: items.length >= 10
      };
    },

    getSearch: function (params) {
      var q = clean((params && params.query) || '');
      if (!q) return { items: [], hasNext: false };
      var html = httpGetHtml(BASE + '/id/search?word=' + encodeURIComponent(q));
      var nodes = select(html, '.novel-result .recommend-item a');
      var items = [];
      for (var i = 0; i < nodes.length; i++) {
        var n = nodes[i];
        var href = fullUrl(n.attrs && n.attrs.href);
        if (!href) continue;
        items.push({
          sourceId: 'noveltoon',
          id: parseIdFromUrl(href),
          title: clean(n.text),
          author: '',
          cover: '',
          synopsis: '',
          genres: [],
          totalChapters: 0,
          reads: null,
          status: 'Ongoing',
          rating: null,
          url: href
        });
      }
      return { items: items, hasNext: false };
    },

    getDetail: function (idOrUrl) {
      var url = fullUrl(idOrUrl);
      var html = httpGetHtml(url);
      var titleNodes = select(html, 'h1.detail-title');
      var authorNodes = select(html, '.detail-author.web-author');
      var descNodes = select(html, '.detail-desc-info');
      var tagNodes = select(html, '.detail-tag-item');
      var coverNodes = select(html, 'meta[property="og:image"]');
      var id = parseIdFromUrl(url);
      var eps = parseEpisodeJson(html).map(function (e) {
        return {
          id: String(e.id),
          number: e.weight,
          title: clean(e.title),
          locked: Boolean(e.is_fee),
          url: BASE + '/id/watch/' + id + '/' + e.id
        };
      }).sort(function (a, b) { return a.number - b.number; });

      return {
        sourceId: 'noveltoon',
        id: id,
        title: titleNodes.length ? clean(titleNodes[0].text) : '',
        author: authorNodes.length ? clean(authorNodes[0].text).replace(/^[^:]*:\s*/, '') : '',
        cover: coverNodes.length && coverNodes[0].attrs ? (coverNodes[0].attrs.content || '') : '',
        synopsis: descNodes.length ? clean(descNodes[0].text) : '',
        genres: tagNodes.map(function (t) { return clean(t.text); }).filter(Boolean),
        totalChapters: eps.length,
        reads: null,
        status: 'Ongoing',
        rating: null,
        url: url,
        chapters: eps
      };
    },

    getChapter: function (chapterIdOrUrl) {
      var url = fullUrl(chapterIdOrUrl);
      var html = httpGetHtml(url);
      if (/let showLock\s*=\s*true/.test(html)) {
        throw new Error('Chapter ini terkunci/berbayar di NovelToon');
      }
      var titleNodes = select(html, 'h1.watch-chapter-title');
      var pNodes = select(html, '.watch-chapter-detail p.watch-page-fiction-content');
      var nextNodes = select(html, 'a.reader-next-episode');
      var paragraphs = pNodes.map(function (p) { return clean(p.text); }).filter(Boolean);
      if (!paragraphs.length) {
        throw new Error('Isi chapter kosong atau struktur halaman berubah');
      }
      return {
        sourceId: 'noveltoon',
        novelId: parseIdFromUrl(url),
        chapterId: String(url),
        title: titleNodes.length ? clean(titleNodes[0].text) : 'Chapter',
        paragraphs: paragraphs,
        prevChapter: null,
        nextChapter: nextNodes.length && nextNodes[0].attrs && nextNodes[0].attrs.href
          ? { id: '', number: 0, title: 'Berikutnya', locked: false, url: fullUrl(nextNodes[0].attrs.href) }
          : null
      };
    }
  };

  globalThis.BunnyPlugin = Plugin;
})();
