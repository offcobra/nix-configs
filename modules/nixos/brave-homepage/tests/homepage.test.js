// Run: nix build .#checks.x86_64-linux.brave-homepage (or node --test tests/homepage.test.js)
const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const { parseSection, parseEntry, loadSection, loadWithCache } = require("../page/homepage.js");

const fixture = fs.readFileSync(path.join(__dirname, "fixtures", "video.md"), "utf8");

test("takes the first five links under the section, skipping the note", () => {
  const entries = parseSection(fixture, "Stream Aggregators", 5);
  assert.deepEqual(
    entries.map((entry) => [entry.name, entry.url]),
    [
      ["Cinejoy", "https://cinejoy.pk/"],
      ["Movy", "https://www.movy.sx/"],
      ["Vumeto", "https://vumeto.live/"],
      ["7Movies", "https://7movies.mn/"],
      ["Catflix", "https://catflix.mov/"],
    ],
  );
});

test("strips link syntax from the description and keeps host and star", () => {
  const [, , , sevenMovies] = parseSection(fixture, "Stream Aggregators", 5);
  assert.equal(sevenMovies.host, "7movies.mn");
  assert.equal(sevenMovies.starred, true);
  assert.equal(
    sevenMovies.description,
    "4K / Dual Audio / External Subs / Ad-Toggle / Mirrors / Discord / Telegram",
  );
});

test("stops at the next heading of the same level", () => {
  const entries = parseSection(fixture, "Stream Aggregators", 50);
  assert.equal(entries.length, 7);
  assert.equal(entries.at(-1).name, "Reelix");
});

test("matches the section name without the heading marker, any case", () => {
  assert.equal(parseSection(fixture, "p-stream forks", 5)[0].name, "P-Stream");
});

test("fails when the section is missing or has no links", () => {
  assert.throws(() => parseSection(fixture, "Live TV", 5), /section "Live TV" not found/);
  assert.throws(() => parseSection("## ▷ Empty\n\n* **Note** - nothing\n", "Empty", 5), /has no links/);
});

test("rejects invalid arguments", () => {
  assert.throws(() => parseSection(fixture, "Stream Aggregators", 0), RangeError);
  assert.throws(() => parseSection(fixture, "", 5), TypeError);
  assert.throws(() => parseSection(undefined, "Stream Aggregators", 5), TypeError);
});

test("never turns a non-http link into a card", () => {
  assert.equal(parseEntry("* **[Bad](javascript:alert(1))** - x"), null);
  assert.equal(parseEntry("* **[Bad](data:text/html,hi)** - x"), null);
  assert.equal(parseEntry("* **[Bad](not a url)** - x"), null);
});

test("only a link that opens the bullet makes a card", () => {
  assert.equal(parseEntry("* **Note** Install an [adblocker](https://a.example/) first."), null);
  assert.equal(parseEntry("* Plain text with [a link](https://a.example/) - x"), null);
  assert.equal(parseEntry("* [P-Stream](https://pstream.mov/) - 4K").name, "P-Stream");
});

test("keeps a name that contains ' - '", () => {
  const entry = parseEntry("* ⭐ **[Foo - Bar](https://foo.example/)** - 4K / [Discord](https://d.example/)");
  assert.equal(entry.name, "Foo - Bar");
  assert.equal(entry.description, "4K / Discord");
  assert.equal(entry.starred, true);
});

const config = { source: "https://example.invalid/video.md", section: "Stream Aggregators", count: 2 };
const okFetch = async () => ({ ok: true, status: 200, text: async () => fixture });
const failFetch = async () => {
  throw new Error("offline");
};
function memoryStorage(initial = {}) {
  const data = { ...initial };
  return {
    data,
    getItem: (key) => (key in data ? data[key] : null),
    setItem: (key, value) => {
      data[key] = value;
    },
  };
}
const cacheKey = "brave-homepage:" + config.source + "#" + config.section;

test("loadWithCache stores fresh entries and serves them when offline", async () => {
  const storage = memoryStorage();
  const fresh = await loadWithCache(config, okFetch, storage);
  assert.equal(fresh.stale, null);
  assert.ok(storage.data[cacheKey]);

  const offline = await loadWithCache(config, failFetch, storage);
  assert.deepEqual(offline.entries.map((entry) => entry.name), ["Cinejoy", "Movy"]);
  assert.match(offline.stale.error.message, /offline/);
});

test("loadWithCache fails with the fetch error when there is no usable copy", async () => {
  await assert.rejects(loadWithCache(config, failFetch, memoryStorage()), /offline/);
  await assert.rejects(loadWithCache(config, failFetch, null), /offline/);
  const corrupt = memoryStorage({ [cacheKey]: "{not json" });
  await assert.rejects(loadWithCache(config, failFetch, corrupt), /offline/);
});

test("a failing storage never hides fresh entries", async () => {
  const throwing = {
    getItem() {
      throw new Error("blocked");
    },
    setItem() {
      throw new Error("quota");
    },
  };
  const result = await loadWithCache(config, okFetch, throwing);
  assert.equal(result.stale, null);
  assert.equal(result.entries.length, 2);
  assert.equal((await loadWithCache(config, okFetch, null)).entries.length, 2);
});

test("cached entries are checked again before use", async () => {
  const tampered = JSON.stringify({
    time: 1,
    entries: [
      { name: "Evil", url: "javascript:alert(1)" },
      { name: 42, url: "https://x.example/" },
      { name: "Good", url: "https://good.example/", description: "ok" },
    ],
  });
  const result = await loadWithCache(config, failFetch, memoryStorage({ [cacheKey]: tampered }));
  assert.deepEqual(result.entries.map((entry) => entry.url), ["https://good.example/"]);

  const allBad = JSON.stringify({ time: 1, entries: [{ name: "Evil", url: "javascript:alert(1)" }] });
  await assert.rejects(loadWithCache(config, failFetch, memoryStorage({ [cacheKey]: allBad })), /offline/);
});

test("loadSection reports HTTP errors", async () => {
  const fetchImpl = async () => ({ ok: false, status: 404, text: async () => "" });
  await assert.rejects(
    loadSection({ source: "https://example.invalid/x.md", section: "S", count: 1 }, fetchImpl),
    /HTTP 404/,
  );
});

test("loadSection parses a successful response", async () => {
  const fetchImpl = async () => ({ ok: true, status: 200, text: async () => fixture });
  const entries = await loadSection(
    { source: "https://example.invalid/video.md", section: "Stream Aggregators", count: 2 },
    fetchImpl,
  );
  assert.deepEqual(entries.map((entry) => entry.name), ["Cinejoy", "Movy"]);
});
