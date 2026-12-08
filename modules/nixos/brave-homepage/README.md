# Brave homepage (feature `brave-homepage`)

A local start page for Brave that shows link cards, pulled live from sections
of the [FMHY](https://fmhy.net) wiki. Brave opens it at startup and on the
home button. It should also open in every new tab, but that is unverified:
Brave has its own new-tab page and may ignore `NewTabPageLocation` (check with
`brave://policy` and a new tab).

Enabled on: `minipc` only.

## How it works

```bash
modules/nixos/brave-homepage
├── brave-homepage.nix   # NixOS feature: builds the page, writes the Brave policy; flake check
├── _sections.nix        # Data: which rows to show (title, source, section, count, page)
├── page/
│  ├── index.html
│  ├── homepage.js       # Fetch + parse Markdown, cache, render cards
│  └── style.css         # Layout; colours come from the generated theme.css
└── tests/
   ├── homepage.test.js  # Parser and cache tests (node --test)
   └── fixtures/video.md # Trimmed copy of the FMHY source, for offline tests
```

1. At build time the page is copied to the Nix store together with two
   generated files: `sections.js` (from `_sections.nix`, validated) and
   `theme.css` (the base16 palette of `settings.user.colorTheme`).
2. `/etc/brave/policies/managed/homepage.json` points `HomepageLocation`,
   `NewTabPageLocation` and `RestoreOnStartupURLs` at
   `file:///nix/store/…-brave-homepage/index.html`.
3. When the page opens, it fetches each row's `source` (raw Markdown on GitHub,
   served with `access-control-allow-origin: *`), finds the heading named in
   `section`, and turns the first `count` bullet links into cards. Each card
   shows the site's favicon, or the first letter if the site has none.
   Only a link that opens a bullet counts (`* 🌟 **[Name](url)** … - notes`),
   so notes and plain text in the section are skipped.
4. The last good result is kept in `localStorage`. If a fetch fails, the page
   shows that copy and says how old it is; with no copy it shows the error and
   the "Open on FMHY" link. Storage that is blocked, full or corrupt never
   hides fresh cards, and cached entries are checked again before use.
5. Any change to `page/` or `_sections.nix` gives the page a new store path,
   so the policy changes too. Brave reads policies when it starts: restart it
   after `nixos-rebuild switch`.

## Common tasks

- **Add a row** (e.g. Anime Streaming): add an entry to `_sections.nix` with
  the raw file under `https://raw.githubusercontent.com/fmhy/edit/main/docs/`
  and the heading text as `section`.
- **Enable on another host**: add `brave-homepage` to its `features`.
- **Run the tests**: `nix build .#checks.x86_64-linux.brave-homepage`.
  It runs the JS tests (parser, offline cache, storage failures, unsafe
  links) and checks that `_sections.nix` validation rejects bad rows.
  Rendering is not tested automatically; open the page in a throwaway profile:
  `brave --user-data-dir="$(mktemp -d)" --no-first-run file://<store path>/index.html`
- **Check the policy on the host**: open `brave://policy`. The six policies
  should be listed with status OK.

## Decisions

- **Static page plus a browser policy, not an extension or a dashboard
  service.** It stays declarative, needs no server, and the browser fetches
  the data live, so FMHY's daily reordering shows up without a rebuild. We
  rejected a self-hosted dashboard (gethomepage/Homarr) because it is a
  service to run. We rejected a custom extension because it needs a signing
  key and a version bump per change. Ready-made new-tab extensions were
  rejected because their settings cannot be preset.
- **Parse the raw Markdown from GitHub, not the rendered fmhy.net page.** Raw
  GitHub allows cross-origin reads; fmhy.net does not. Markdown is also more
  stable to parse than generated HTML.
- **Managed (enforced) policy, not recommended.** The page is meant to be the
  configuration, not a suggestion, and the repo is the place to change it. It
  also means the startup setting can't be changed in Brave's settings UI.
- **Classic scripts, no ES modules.** Chromium blocks module scripts on
  `file://` pages.
- **Third-party content is never trusted:** only `http(s)` links become cards,
  and all text is set with `textContent` (no HTML injection).
- **Favicons load straight from each site.** Opening a tab contacts those
  sites, much as clicking a card would. Using a favicon proxy (Google,
  DuckDuckGo) was rejected because it would send the list to a third party
  instead.
- **Tests run with Node in a flake check.** They are the first `checks` output
  in this repo. Parsing is where this feature breaks when FMHY changes its
  format, so that is what the tests cover, offline against a fixture.
