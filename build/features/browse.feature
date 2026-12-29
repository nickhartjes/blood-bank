Feature: Home, tag pages and the feed

  @ID-SITE-11
  Scenario: Browse a tag
    Given the listing "alice/csv_plus"
    And the listing "bob/fetch"
    And the listing "carol/server"
    And the listing "dave/other"
    And the listing "alice/csv_plus" has topic "http" and score 40
    And the listing "bob/fetch" has topic "http" and score 85
    And the listing "carol/server" has topic "http" and score 60
    And the listing "dave/other" has topic "cli" and score 99
    When the site is built
    Then the tag page "http" lists, in order:
      """
      bob/fetch
      carol/server
      alice/csv_plus
      """

  @ID-SITE-12
  Scenario: New packages feed
    Given the listing "alice/csv_plus"
    And the listing "bob/fresh"
    And the listing "bob/fresh" was first seen 0 days ago
    When the site is built
    Then the feed's first entry is "bob/fresh"
    And the feed has 2 entries

  @ID-SITE-14
  Scenario: Footer on every page
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has topic "csv" and score 50
    And the first-party package "http"
    When the site is built
    Then every page has the footer
