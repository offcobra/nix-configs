// Feature `brave-homepage`: turns sections of FMHY wiki Markdown into link cards.
// Classic script, not an ES module: Chromium refuses module scripts on file:// pages.
(function (root) {
  "use strict";

  const FETCH_TIMEOUT_MS = 10000;
  const CACHE_PREFIX = "brave-homepage:";
  // "* 🌟 **[Name](url)** or [Alt](url) - notes": the entry's own link must open the bullet.
  const ENTRY = /^\s*[*-]\s+([^\p{L}\p{N}\[*]*)(\*\*)?\[([^\]]+)\]\(([^\s)]+)\)\2?(.*)$/u;
  const ALL_LINKS = /\[([^\]]+)\]\([^\s)]+\)/g;

  function parseHeading(line) {
    const match = /^(#{1,6})\s+(.*?)\s*$/.exec(line);
    if (!match) return null;
    // FMHY prefixes headings with markers like "▷ "; compare the words only.
    const text = match[2].replace(/^[^\p{L}\p{N}]+/u, "").trim().toLowerCase();
    return { level: match[1].length, text };
  }

  // Card data from a third party (fetched or cached) -> clean entry, or null.
  // Never lets javascript: or data: URLs through.
  function toSafeEntry(raw) {
    if (!raw || typeof raw.name !== "string" || typeof raw.url !== "string") return null;
    let url;
    try {
      url = new URL(raw.url);
    } catch {
      return null;
    }
    if (url.protocol !== "https:" && url.protocol !== "http:") return null;
    const name = raw.name.replace(/[*_`]/g, "").trim();
    if (name === "") return null;
    return {
      name,
      url: url.href,
      host: url.hostname,
      starred: raw.starred === true,
      description: typeof raw.description === "string" ? raw.description : "",
    };
  }

  function parseEntry(line) {
    const match = ENTRY.exec(line);
    if (!match) return null;
    const [, prefix, , name, url, rest] = match;
    const dash = rest.indexOf(" - ");
    return toSafeEntry({
      name,
      url,
      starred: /🌟|⭐/u.test(prefix),
      description:
        dash < 0 ? "" : rest.slice(dash + 3).replace(ALL_LINKS, "$1").replace(/[*_`]/g, "").trim(),
    });
  }

  function parseSection(markdown, section, count) {
    if (typeof markdown !== "string") throw new TypeError("markdown must be a string");
    if (typeof section !== "string" || section.trim() === "") {
      throw new TypeError("section must be a non-empty string");
    }
    if (!Number.isInteger(count) || count < 1) {
      throw new RangeError(`count must be a positive integer, got ${count}`);
    }

    const lines = markdown.split(/\r?\n/);
    const wanted = section.trim().toLowerCase();
    const start = lines.findIndex((line) => parseHeading(line)?.text === wanted);
    if (start < 0) throw new Error(`section "${section}" not found`);
    const level = parseHeading(lines[start]).level;

    const entries = [];
    for (let i = start + 1; i < lines.length && entries.length < count; i++) {
      const heading = parseHeading(lines[i]);
      if (heading && heading.level <= level) break;
      const entry = parseEntry(lines[i]);
      if (entry) entries.push(entry);
    }
    if (entries.length === 0) throw new Error(`section "${section}" has no links`);
    return entries;
  }

  async function loadSection(config, fetchImpl) {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), FETCH_TIMEOUT_MS);
    try {
      const response = await fetchImpl(config.source, { signal: controller.signal });
      if (!response.ok) throw new Error(`HTTP ${response.status} from ${config.source}`);
      return parseSection(await response.text(), config.section, config.count);
    } finally {
      clearTimeout(timer);
    }
  }

  // Any storage failure (blocked, full, corrupt, tampered) reads as "no cache".
  function readCache(storage, key) {
    try {
      const cached = JSON.parse(storage.getItem(key));
      const entries = cached.entries.map(toSafeEntry).filter(Boolean);
      if (entries.length === 0) return null;
      return { time: Number.isFinite(cached.time) ? cached.time : 0, entries };
    } catch {
      return null;
    }
  }

  // Fresh entries if the fetch works, else the last good copy marked stale; throws if neither.
  async function loadWithCache(config, fetchImpl, storage) {
    const key = CACHE_PREFIX + config.source + "#" + config.section;
    try {
      const entries = await loadSection(config, fetchImpl);
      try {
        storage.setItem(key, JSON.stringify({ time: Date.now(), entries }));
      } catch {
        // Best effort: a full or blocked storage must not hide fresh cards.
      }
      return { entries, stale: null };
    } catch (error) {
      const cached = readCache(storage, key);
      if (!cached) throw error;
      return { entries: cached.entries, stale: { time: cached.time, error } };
    }
  }

  function browserStorage() {
    try {
      return root.localStorage;
    } catch {
      return null; // the getter throws when site data is blocked
    }
  }

  function element(tag, className, text) {
    const node = document.createElement(tag);
    if (className) node.className = className;
    if (text) node.textContent = text;
    return node;
  }

  function renderCard(entry) {
    const card = element("a", "card");
    card.href = entry.url;

    const poster = element("div", "poster");
    const letter = element("span", "letter", entry.name.charAt(0).toUpperCase());
    const icon = element("img", "icon");
    icon.alt = "";
    icon.referrerPolicy = "no-referrer";
    icon.addEventListener("load", () => poster.classList.add("has-icon"));
    icon.src = `https://${entry.host}/favicon.ico`;
    poster.append(letter, icon);
    if (entry.starred) poster.append(element("span", "badge", "★"));

    card.append(
      poster,
      element("span", "name", entry.name),
      element("span", "host", entry.host),
      element("span", "description", entry.description),
    );
    return card;
  }

  function renderSection(config, container) {
    const section = element("section", "row");
    const header = element("header");
    const more = element("a", "more", "Open on FMHY ↗");
    more.href = config.page;
    header.append(element("h2", null, config.title), more);
    const status = element("p", "status", "Loading…");
    const grid = element("div", "grid");
    section.append(header, status, grid);
    container.append(section);
    return { status, grid };
  }

  async function startSection(config, container) {
    const { status, grid } = renderSection(config, container);
    try {
      const { entries, stale } = await loadWithCache(config, root.fetch.bind(root), browserStorage());
      grid.replaceChildren(...entries.map(renderCard));
      if (!stale) {
        status.remove();
        return;
      }
      const when = new Date(stale.time).toLocaleString();
      status.textContent = `Offline copy from ${when} (${stale.error.message})`;
    } catch (error) {
      status.textContent = `Could not load: ${error.message}. Use "Open on FMHY".`;
    }
    status.classList.add("error");
  }

  function start(sections, container) {
    if (!Array.isArray(sections) || sections.length === 0) {
      container.append(element("p", "status error", "No sections configured (sections.js)."));
      return;
    }
    sections.forEach((config) => startSection(config, container));
  }

  const api = { parseSection, parseEntry, loadSection, loadWithCache, start };
  if (typeof module === "object" && module.exports) module.exports = api;
  else root.Homepage = api;
})(typeof window === "undefined" ? globalThis : window);
