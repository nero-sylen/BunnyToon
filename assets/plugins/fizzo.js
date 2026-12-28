/**
 * BunnyToon Plugin: Fizzo (Novel Only)
 * Kontrak seragam QuickJS — menggunakan globalThis.__httpGet
 */
(function () {
  'use strict';

  var BASE = 'https://fizzo.org';
  var AID = 4171;
  var UA = 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36';

  var KATALOG_NOVEL = [
    '7834254143144328446', '7676194070472948990', '7815570147996859646',
    '7674168897855028477', '7818504546040151294', '7495214561901935870',
    '7542265921432190154', '7461057430407871682', '7716241953918024957',
    '7917334235046739197', '7395036694103194826'
  ];

  var _cache = {};
  var CACHE_MS = 10 * 60 * 1000;

  function httpGetJson(url) {
    var cached = _cache[url];
    if (cached && (Date.now() - cached.time) < CACHE_MS) {
      return cached.data;
    }
    var raw = globalThis.__httpGet(url, JSON.stringify({
      'user-agent': UA,
      'accept': 'application/json'
    }));
    var res = JSON.parse(raw);
    if (res.status !== 200) {
      throw new Error('Fizzo HTTP ' + res.status);
    }
    var parsed = JSON.parse(res.body);
    if (parsed.code !== 0) {
      throw new Error('Fizzo API code ' + parsed.code + ': ' + (parsed.message || 'error'));
    }
    var data = parsed.data || {};
    _cache[url] = { time: Date.now(), data: data };
    return data;
  }

  function extractId(input) {
    var s = String(input || '').trim();
    var m = s.match(/[?&](?:bid|sid|book_id)=(\d{6,})/) || s.match(/^(\d{6,})$/);
    if (!m) throw new Error('ID atau URL share Fizzo tidak valid');
    return m[1];
  }

  function parseGenres(d) {
    try {
      var list = JSON.parse(d.category_info || '[]');
      var out = [];
      for (var i = 0; i < list.length; i++) {
        var name = String(list[i].Name || '').replace(/-+$/, '').trim();
        if (name) out.push(name);
      }
      return out;
    } catch (e) {
      return [];
    }
  }

  function parseStatus(d) {
    try {
      return JSON.parse(d.show_creation_status_v2 || '{}').other_scene || 'Ongoing';
    } catch (e) {
      return 'Ongoing';
    }
  }

  function stripHtmlToParagraphs(html) {
    var parts = String(html || '').split(/<\/p\s*>|<br\s*\/?>\s*<br\s*\/?>/i);
    var out = [];
    for (var i = 0; i < parts.length; i++) {
      var text = parts[i]
        .replace(/<script[\s\S]*?<\/script>/gi, ' ')
        .replace(/<style[\s\S]*?<\/style>/gi, ' ')
        .replace(/<[^>]+>/g, ' ')
        .replace(/&nbsp;/gi, ' ')
        .replace(/&amp;/gi, '&')
        .replace(/&lt;/gi, '<')
        .replace(/&gt;/gi, '>')
        .replace(/&quot;/gi, '"')
        .replace(/&#0?39;|&apos;/gi, "'")
        .replace(/&#(\d+);/g, function (_, n) { return String.fromCharCode(parseInt(n, 10)); })
        .replace(/\s+/g, ' ')
        .trim();
      if (text) out.push(text);
    }
    return out;
  }

  function fetchBookInfo(id) {
    var url = BASE + '/i18n_novel/book/land_page_info/v1/?aid=' + AID + '&book_id=' + encodeURIComponent(id);
    var d = httpGetJson(url);
    if (!d || !d.book_id) throw new Error('Novel tidak ditemukan di Fizzo');
    return d;
  }

  function mapItem(d) {
    return {
      sourceId: 'fizzo',
      id: String(d.book_id),
      title: d.book_name || '',
      author: d.author || 'Anonim',
      cover: d.thumb_url || '',
      synopsis: d.abstract || d.raw_abstract || '',
      genres: parseGenres(d),
      totalChapters: (d.item_list || []).length,
      reads: d.reading_user_num != null ? String(d.reading_user_num) : null,
      status: parseStatus(d),
      rating: null,
      url: BASE + '/page/share/?bid=' + d.book_id + '&isNew=1'
    };
  }

  function loadCatalog() {
    var items = [];
    for (var i = 0; i < KATALOG_NOVEL.length; i++) {
      try {
        var d = fetchBookInfo(KATALOG_NOVEL[i]);
        if (String(d.genre || '0') === '0') {
          items.push(mapItem(d));
        }
      } catch (e) {
        // skip satu buku yang gagal agar katalog lain tetap tampil
      }
    }
    return items;
  }

  function collectGenres(items) {
    var seen = {};
    var out = ['Semua'];
    for (var i = 0; i < items.length; i++) {
      var gs = items[i].genres || [];
      for (var j = 0; j < gs.length; j++) {
        var key = gs[j].toLowerCase();
        if (!seen[key]) {
          seen[key] = true;
          out.push(gs[j]);
        }
      }
    }
    return out;
  }

  var Plugin = {
    getMeta: function () {
      return {
        id: 'fizzo',
        name: 'Fizzo Novel',
        language: 'id',
        supportsSearch: true,
        supportsPagination: false,
        note: 'Katalog publik terindeks + dukung input ID atau link share langsung.'
      };
    },

    getHome: function () {
      var items = loadCatalog();
      return {
        featured: items.slice(0, 5),
        items: items,
        tags: collectGenres(items),
        hasNext: false
      };
    },

    getCatalog: function (params) {
      var p = params || {};
      var genre = String(p.tag || p.genre || '').trim().toLowerCase();
      var items = loadCatalog();
      var tags = collectGenres(items);
      if (genre && genre !== 'semua' && genre !== 'all') {
        items = items.filter(function (b) {
          return (b.genres || []).some(function (g) {
            return g.toLowerCase() === genre;
          });
        });
      }
      return {
        items: items,
        tags: tags,
        page: 1,
        hasNext: false
      };
    },

    getSearch: function (params) {
      var q = String((params && params.query) || '').trim();
      if (!q) return { items: [], hasNext: false };

      if (/^\d{6,}$/.test(q) || /[?&](bid|sid)=\d{6,}/.test(q)) {
        var d = fetchBookInfo(extractId(q));
        return { items: [mapItem(d)], hasNext: false };
      }

      var kw = q.toLowerCase();
      var items = loadCatalog().filter(function (b) {
        return b.title.toLowerCase().indexOf(kw) !== -1 ||
          b.author.toLowerCase().indexOf(kw) !== -1 ||
          b.synopsis.toLowerCase().indexOf(kw) !== -1 ||
          b.genres.some(function (g) { return g.toLowerCase().indexOf(kw) !== -1; });
      });
      return { items: items, hasNext: false };
    },

    getDetail: function (idOrUrl) {
      var bid = extractId(idOrUrl);
      var d = fetchBookInfo(bid);
      var base = mapItem(d);
      var itemList = d.item_list || [];
      var titleList = d.title_list || [];
      var chapters = [];
      for (var i = 0; i < itemList.length; i++) {
        chapters.push({
          id: String(itemList[i]),
          number: i + 1,
          title: titleList[i] || ('Bab ' + (i + 1)),
          locked: false,
          url: bid + ':' + String(itemList[i])
        });
      }
      base.chapters = chapters;
      return base;
    },

    getChapter: function (chapterIdOrUrl, bookId) {
      var bid = '';
      var itemId = '';
      var raw = String(chapterIdOrUrl || '');
      if (raw.indexOf(':') !== -1) {
        var pair = raw.split(':');
        bid = extractId(pair[0]);
        itemId = pair[1];
      } else {
        bid = extractId(bookId);
        itemId = raw;
      }

      var d = fetchBookInfo(bid);
      var itemList = d.item_list || [];
      var titleList = d.title_list || [];
      var idx = itemList.indexOf(itemId);
      if (idx === -1) {
        var num = parseInt(itemId, 10);
        if (!isNaN(num) && num >= 1 && num <= itemList.length) {
          idx = num - 1;
          itemId = String(itemList[idx]);
        }
      }

      var url = BASE + '/i18n_novel/reader/item/land_page_content/v1/?aid=' + AID +
        '&item_id=' + encodeURIComponent(itemId) + '&book_id=' + encodeURIComponent(bid);
      var contentData = httpGetJson(url);
      var paragraphs = stripHtmlToParagraphs(contentData.content || '');
      if (!paragraphs.length) {
        throw new Error('Isi bab kosong atau terkunci di sumbernya');
      }

      var nextChapter = (idx >= 0 && idx + 1 < itemList.length)
        ? {
            id: String(itemList[idx + 1]),
            number: idx + 2,
            title: titleList[idx + 1] || ('Bab ' + (idx + 2)),
            locked: false,
            url: bid + ':' + String(itemList[idx + 1])
          }
        : null;

      var prevChapter = (idx > 0)
        ? {
            id: String(itemList[idx - 1]),
            number: idx,
            title: titleList[idx - 1] || ('Bab ' + idx),
            locked: false,
            url: bid + ':' + String(itemList[idx - 1])
          }
        : null;

      return {
        sourceId: 'fizzo',
        novelId: bid,
        chapterId: itemId,
        title: contentData.title || (idx >= 0 ? titleList[idx] : 'Bab'),
        paragraphs: paragraphs,
        prevChapter: prevChapter,
        nextChapter: nextChapter
      };
    }
  };

  globalThis.BunnyPlugin = Plugin;
})();
