/**
 * BunnyToon Plugin: Wattpad
 * Kontrak seragam QuickJS — menggunakan globalThis.__httpGet
 */
(function () {
  'use strict';

  var API = 'https://api.wattpad.com';
  var WEB = 'https://www.wattpad.com';
  var UA = 'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36';
  var DEFAULT_LANG = 20; // Bahasa Indonesia
  var MAX_PAGES = 10;

  var _cache = {};
  var CACHE_MS = 5 * 60 * 1000;

  function httpGet(url, accept) {
    var cached = _cache[url];
    if (cached && (Date.now() - cached.time) < CACHE_MS) {
      return cached.body;
    }
    var raw = globalThis.__httpGet(url, JSON.stringify({
      'user-agent': UA,
      'accept': accept || 'application/json,text/html,*/*'
    }));
    var res = JSON.parse(raw);
    if (res.status !== 200) {
      throw new Error('Wattpad HTTP ' + res.status);
    }
    _cache[url] = { time: Date.now(), body: res.body };
    return res.body;
  }

  function httpGetJson(url) {
    return JSON.parse(httpGet(url, 'application/json'));
  }

  function extractId(input) {
    var s = String(input || '').trim();
    var m = s.match(/(?:story\/)?(\d{3,})/);
    if (!m) throw new Error('ID atau URL Wattpad tidak valid');
    return m[1];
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

  function mapStory(s) {
    var u = s.user || {};
    var tags = Array.isArray(s.tags) ? s.tags : [];
    return {
      sourceId: 'wattpad',
      id: String(s.id),
      title: s.title || '',
      author: u.fullname || u.name || 'Anonim',
      cover: s.cover || '',
      synopsis: s.description || '',
      genres: tags,
      totalChapters: s.numParts != null ? s.numParts : 0,
      reads: s.readCount != null ? String(s.readCount) : null,
      status: s.completed ? 'Tamat' : 'Ongoing',
      rating: s.rating != null ? String(s.rating) : null,
      url: s.url || (WEB + '/story/' + s.id)
    };
  }

  function fetchCategories() {
    var data = httpGetJson(API + '/v4/categories');
    var list = (data && data.categories) || [];
    var tags = ['Semua'];
    for (var i = 0; i < list.length; i++) {
      if (list[i].name) tags.push(list[i].name);
    }
    return tags;
  }

  var Plugin = {
    getMeta: function () {
      return {
        id: 'wattpad',
        name: 'Wattpad',
        language: 'id',
        supportsSearch: true,
        supportsPagination: true,
        note: 'API publik Wattpad v3/v4 tanpa login. Bab berbayar/terkunci tidak dibypass.'
      };
    },

    getHome: function () {
      var data = httpGetJson(API + '/v4/stories?limit=20&offset=0&language=' + DEFAULT_LANG + '&filter=hot');
      var stories = ((data && data.stories) || []).map(mapStory);
      var tags = ['Semua', 'Romance', 'Fantasy', 'Action', 'Horror', 'Teen Fiction', 'Drama'];
      try { tags = fetchCategories().slice(0, 15); } catch (e) {}
      return {
        featured: stories.slice(0, 5),
        items: stories,
        tags: tags,
        hasNext: !!(data && data.nextUrl)
      };
    },

    getCatalog: function (params) {
      var p = params || {};
      var page = Math.max(1, parseInt(p.page || '1', 10) || 1);
      var limit = 20;
      var offset = (page - 1) * limit;
      var tag = String(p.tag || p.genre || '').trim();
      var qs = 'limit=' + limit + '&offset=' + offset + '&language=' + DEFAULT_LANG;
      if (tag && tag.toLowerCase() !== 'semua' && tag.toLowerCase() !== 'all') {
        qs += '&tag=' + encodeURIComponent(tag.replace(/^#/, ''));
      }
      var data = httpGetJson(API + '/v4/stories?' + qs);
      var stories = ((data && data.stories) || []).map(mapStory);
      return {
        items: stories,
        tags: ['Semua', 'Romance', 'Fantasy', 'Action', 'Horror', 'Teen Fiction', 'Drama'],
        page: page,
        hasNext: !!(data && data.nextUrl)
      };
    },

    getSearch: function (params) {
      var p = params || {};
      var q = String(p.query || '').trim();
      if (!q) return { items: [], hasNext: false };
      var page = Math.max(1, parseInt(p.page || '1', 10) || 1);
      var limit = 20;
      var offset = (page - 1) * limit;
      var data = httpGetJson(API + '/v4/stories?query=' + encodeURIComponent(q) + '&limit=' + limit + '&offset=' + offset + '&language=' + DEFAULT_LANG);
      return {
        items: ((data && data.stories) || []).map(mapStory),
        page: page,
        hasNext: !!(data && data.nextUrl)
      };
    },

    getDetail: function (idOrUrl) {
      var sid = extractId(idOrUrl);
      var data = httpGetJson(WEB + '/api/v3/stories/' + sid);
      if (!data || !data.id) throw new Error('Cerita Wattpad tidak ditemukan');
      var base = mapStory(data);
      var parts = data.parts || [];
      var chapters = [];
      for (var i = 0; i < parts.length; i++) {
        chapters.push({
          id: String(parts[i].id),
          number: i + 1,
          title: parts[i].title || ('Bagian ' + (i + 1)),
          locked: false,
          url: String(parts[i].id)
        });
      }
      base.chapters = chapters;
      return base;
    },

    getChapter: function (chapterIdOrUrl) {
      var pid = extractId(chapterIdOrUrl);
      var meta = httpGetJson(WEB + '/v4/parts/' + pid + '?fields=id,title,pages');
      var totalPages = (meta && meta.pages) ? meta.pages : 1;
      var take = Math.min(totalPages, MAX_PAGES);
      var paragraphs = [];
      for (var h = 1; h <= take; h++) {
        var html = httpGet(WEB + '/apiv2/?m=storytext&id=' + pid + '&page=' + h, 'text/html');
        var list = stripHtmlToParagraphs(html);
        for (var j = 0; j < list.length; j++) {
          paragraphs.push(list[j]);
        }
      }
      if (!paragraphs.length) {
        throw new Error('Isi bab kosong atau terkunci (paywall/mature) — tidak dibypass');
      }
      return {
        sourceId: 'wattpad',
        novelId: '',
        chapterId: pid,
        title: (meta && meta.title) || 'Bagian',
        paragraphs: paragraphs,
        prevChapter: null,
        nextChapter: null
      };
    }
  };

  globalThis.BunnyPlugin = Plugin;
})();
