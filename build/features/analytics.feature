@only-binary
Feature: Page view counts
  With a GoatCounter code the site counts page views: no cookies, and only the page path is
  sent. Without one, nothing is counted and nothing leaves the site.

  @ID-SITE-42
  Scenario: Counted with a GoatCounter code
    Given the listing "alice/csv_plus"
    When the build program runs with site URL "https://example.github.io/blood-bank/" and GoatCounter code "bloodbank"
    Then the build succeeds
    And the built "index.html" mentions '<script data-goatcounter="https://bloodbank.goatcounter.com/count" async src="/blood-bank/static/vendor/goatcounter.js"></script>'
    And the built "index.html" mentions "connect-src 'self' https://bloodbank.goatcounter.com;"
    And the built "p/alice/csv_plus/index.html" mentions "Page views are counted with GoatCounter"
    And the built "p/alice/csv_plus/index.html" mentions '<a href="https://bloodbank.goatcounter.com">Site stats</a>'

  @ID-SITE-43
  Scenario: Not counted without a code
    Given the listing "alice/csv_plus"
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    Then the build succeeds
    And the built "index.html" does not mention "goatcounter"
    And the built "p/alice/csv_plus/index.html" does not mention "GoatCounter"

  @ID-SITE-44
  Scenario: A code that isn't a GoatCounter name
    Given the listing "alice/csv_plus"
    When the build program runs with site URL "https://example.github.io/blood-bank/" and GoatCounter code "x.evil.com 'unsafe-inline'"
    Then the build fails
    And its output says "--goatcounter"

  Scenario: An empty code means no counting
    Given the listing "alice/csv_plus"
    When the build program runs with site URL "https://example.github.io/blood-bank/" and GoatCounter code ""
    Then the build succeeds
    And the built "index.html" does not mention "goatcounter"
