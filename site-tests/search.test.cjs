// Unit tests for static/search.js's ranking (SITE-13). Run with `mise run test:js`.
"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const path = require("node:path");
const { rank } = require(path.join(__dirname, "..", "static", "search.js"));

function entry(key, extra) {
  const parts = key.split("/");
  return Object.assign(
    { key, name: parts[parts.length - 1], location: key, description: "", tags: [], excerpt: "", score: 50, first_party: false, url: "/p/" + key + "/" },
    extra || {},
  );
}

const entries = [
  entry("alice/csv_plus", { description: "Fast CSV parsing", tags: ["csv", "parsing"], score: 60 }),
  entry("bob/csv", { description: "CSV", score: 30 }),
  entry("carol/tables", { description: "Tables, with CSV export", score: 90 }),
  entry("dave/json", { description: "JSON for Blood", excerpt: "no comma separated values here", score: 99 }),
  entry("erin/readme_only", { excerpt: "Reads csv files line by line", score: 80 }),
];

test("an exact name beats a prefix, a prefix beats a description", () => {
  assert.deepEqual(rank(entries, "csv").map((e) => e.key), ["bob/csv", "alice/csv_plus", "carol/tables", "erin/readme_only"]);
});

test("search is case-insensitive and ignores extra spaces", () => {
  assert.deepEqual(rank(entries, "  CSV_Plus ").map((e) => e.key), ["alice/csv_plus"]);
});

test("every term must match", () => {
  assert.deepEqual(rank(entries, "csv parsing").map((e) => e.key), ["alice/csv_plus"]);
  assert.deepEqual(rank(entries, "csv nothing"), []);
});

test("equal matches are ordered by quality score, then key", () => {
  const xs = [entry("a/x", { description: "web", score: 10 }), entry("b/y", { description: "web", score: 70 }), entry("c/z", { description: "web", score: 70 })];
  assert.deepEqual(rank(xs, "web").map((e) => e.key), ["b/y", "c/z", "a/x"]);
});

test("owner and README text are searchable", () => {
  assert.deepEqual(rank(entries, "dave").map((e) => e.key), ["dave/json"]);
  assert.deepEqual(rank(entries, "line by").map((e) => e.key), ["erin/readme_only"]);
});

test("an empty query finds nothing", () => {
  assert.deepEqual(rank(entries, "   "), []);
});

test("a repo is found by the name of a package inside it (SITE-24)", () => {
  const repo = entry("mizchi/blood_libs", { packages: ["aes", "sha256"], score: 40 });
  const other = entry("frank/aesthetics", { score: 99 });
  assert.deepEqual(rank([other, repo], "aes").map((e) => e.key), ["mizchi/blood_libs", "frank/aesthetics"]);
  assert.deepEqual(rank([repo], "sha").map((e) => e.key), ["mizchi/blood_libs"]);
});

test("SITE-32: equal match and score go to the repo with more stars", () => {
  const tied = [entry("bob/alpha_csv", { stars: 1 }), entry("bob/zeta_csv", { stars: 40 })];
  assert.deepEqual(rank(tied, "csv").map((e) => e.key), ["bob/zeta_csv", "bob/alpha_csv"]);
});

const { matchedPackage } = require(path.join(__dirname, "..", "static", "search.js"));

test("a hit through a package name says which package", () => {
  const e = entry("nicosuave/iceblood", { packages: ["iceblood", "json_util", "json"] });
  assert.equal(matchedPackage(e, "json"), "json");
  assert.equal(matchedPackage(entry("bob/csv", { packages: ["csv", "csv_extra"] }), "csv"), null);
});

const { categoryLink } = require(path.join(__dirname, "..", "static", "search.js"));

test("SITE-40: a result links to its category", () => {
  assert.deepEqual(categoryLink(entry("bob/fetch", { category: "Web & networking", category_url: "/c/web/" })), { text: "Web & networking", href: "/c/web/" });
  assert.equal(categoryLink(entry("bob/none")), null);
});
