// Unit tests for static/site.js's list ordering (SITE-34). Run with `mise run test:js`.
"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const path = require("node:path");
const { order, sortParam } = require(path.join(__dirname, "..", "static", "site.js"));

const rows = [
  { key: "a/low", score: 50, stars: 1, updated: 300, name: "zed" },
  { key: "b/top", score: 90, stars: 2, updated: 100, name: "alpha" },
  { key: "c/star", score: 50, stars: 40, updated: 200, name: "Mid" },
  { key: "d/tie", score: 90, stars: 2, updated: 50, name: "beta" },
];
const keys = (by) => order(rows, by).map((r) => r.key);

test("SITE-34: stars first, ties by score, then key", () => {
  assert.deepEqual(keys("stars"), ["c/star", "b/top", "d/tie", "a/low"]);
});

test("score first, ties by stars, then key", () => {
  assert.deepEqual(keys("score"), ["b/top", "d/tie", "c/star", "a/low"]);
});

test("latest commit first", () => {
  assert.deepEqual(keys("updated"), ["a/low", "c/star", "b/top", "d/tie"]);
});

test("name A to Z, ignoring case", () => {
  assert.deepEqual(keys("name"), ["b/top", "d/tie", "c/star", "a/low"]);
});

test("the order comes from ?sort=, and anything else means the built order", () => {
  assert.equal(sortParam("?sort=stars"), "stars");
  assert.equal(sortParam("?q=x&sort=name"), "name");
  assert.equal(sortParam("?sort=evil"), "score");
  assert.equal(sortParam(""), "score");
});

const fs = require("node:fs");

test("SITE-42: the GoatCounter copy sends the path, never the query string", () => {
  const src = fs.readFileSync(path.join(__dirname, "..", "static", "vendor", "goatcounter.js"), "utf8");
  assert.ok(!/q:\s*location\.search/.test(src), "does not send location.search as q");
  assert.ok(!/loc\.pathname\s*\+\s*loc\.search/.test(src), "the path has no query string");
  assert.ok(/return loc\.pathname \|\| '\/'/.test(src), "the path is the pathname");
});
