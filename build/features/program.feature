@only-binary
Feature: The build program
  The build reads the index and data folders, writes the whole site, and refuses to publish a
  site with a broken internal link.

  @ID-SITE-17
  Scenario: Served under a sub-path
    Given the listing "alice/csv_plus"
    And the listing "bob/text"
    And the listing "alice/csv_plus" depends on "bob/text"
    And the listing "alice/csv_plus" has topic "csv" and score 70
    And the listing "bob/text" has topic "csv" and score 60
    And the first-party package "http"
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build succeeds
    And every internal link in the built site starts with "/blood-bank/" and resolves

  @ID-SITE-18
  Scenario: Broken internal link
    Given the listing "alice/csv_plus"
    And the static page "about.html" says:
      """
      <!DOCTYPE html><p><a href="/blood-bank/p/nobody/nothing/">gone</a></p>
      """
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build fails
    And its output says "static/about.html links to /blood-bank/p/nobody/nothing/, which was not generated"

  Scenario: A link outside the base path
    Given the listing "alice/csv_plus"
    And the static page "about.html" says:
      """
      <a href="/elsewhere/">x</a>
      """
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build fails
    And its output says "static/about.html links to /elsewhere/, which is outside the site's base path /blood-bank/"

  @ID-CLAIM-14
  Scenario: Owner opts out
    Given the listings "alice/csv_plus" and "bob/text"
    And the blocklist says:
      """
      blocked = ["alice/csv_plus"]
      """
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build succeeds
    And the built site has no page for "alice/csv_plus"
    And the built site has a page for "bob/text"
    And the built "index.html" does not mention "csv_plus"
    And the built "search-index.json" does not mention "csv_plus"
    And the built "feed.xml" does not mention "csv_plus"

  Scenario: A hidden claim removes the listing
    Given the listings "alice/csv_plus" and "bob/text"
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      hidden = true
      """
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build succeeds
    And the built site has no page for "alice/csv_plus"

  Scenario: An invalid claim file stops the build
    Given the listing "alice/csv_plus"
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      color = "red"
      """
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build fails
    And its output says "data/claims/alice/csv_plus.toml:2:"

  @ID-SITE-13
  Scenario: Search by name
    Given the listings "alice/csv_plus" and "bob/text"
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    And a visitor searches the built site for "csv"
    Then the results start with "alice/csv_plus"
    And the results include "alice/csv_plus" but not "bob/text"

  @ID-SITE-24
  Scenario: Search finds a package in a repo
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/sha"
    And the listing "bob/text"
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    And a visitor searches the built site for "sha"
    Then the results start with "mizchi/blood_libs"
    And the results include "mizchi/blood_libs" but not "bob/text"
