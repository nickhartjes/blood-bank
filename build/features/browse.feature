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
    And the listing "bob/tables"
    And the listing "bob/tables" has topic "csv" and score 50
    And the first-party package "http"
    When the site is built
    Then every page has the footer

  Scenario: A tag on one listing gets no page
    Given the listing "alice/csv_plus"
    And the listing "bob/fetch"
    And the listing "alice/csv_plus" has topic "csv" and score 50
    And the listing "bob/fetch" has topic "http" and score 50
    And the listing "alice/csv_plus" has topic "http" and score 50
    When the site is built
    Then the site has a tag page "http"
    And the site has no tag page "csv"
    And the page for "alice/csv_plus" shows "<li><span>csv</span></li>"

  @ID-SITE-20
  Scenario: Tags that only say "Blood" are not shown
    Given the listing "alice/csv_plus"
    And the listing "bob/fetch"
    And the listing "alice/csv_plus" has topic "blood-package" and score 50
    And the listing "bob/fetch" has topic "blood-package" and score 50
    And the listing "alice/csv_plus" has topic "blood-lang" and score 50
    And the listing "bob/fetch" has topic "blood-lang" and score 50
    When the site is built
    Then the site has no tag page "blood-package"
    And the site has no tag page "blood-lang"
    And the page for "alice/csv_plus" does not show "blood-package"
    And the page for "alice/csv_plus" does not show "blood-lang"

  Scenario: First-party packages do not show the Blood repo's topics
    Given the first-party package "http"
    And the first-party package "json"
    And the listing "anomalyco/blood/pkg/http" has topic "compiler" and score 50
    And the listing "anomalyco/blood/pkg/json" has topic "compiler" and score 50
    And the listings "alice/lexer" and "bob/parser"
    And the listing "alice/lexer" has topic "cli" and score 60
    And the listing "bob/parser" has topic "cli" and score 50
    And the listing "anomalyco/blood/pkg/http" has topic "cli" and score 99
    When the site is built
    Then the site has no tag page "compiler"
    And the page for "anomalyco/blood/pkg/http" does not show "compiler"
    And the tag page "cli" lists, in order:
      """
      alice/lexer
      bob/parser
      """

  @ID-SITE-19
  Scenario: A tag used by one repo's packages gets no page
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/sha"
    And the listing "mizchi/blood_libs/pkgs/aes" has topic "crypto" and score 50
    And the listing "mizchi/blood_libs/pkgs/sha" has topic "crypto" and score 50
    When the site is built
    Then the site has no tag page "crypto"
    And the page for "mizchi/blood_libs/pkgs/aes" shows "<li><span>crypto</span></li>"
