Feature: Categories

  @ID-SITE-26
  Scenario: Category from a topic
    Given the listing "bob/fetch"
    And the listing "bob/fetch" has topic "http" and score 50
    When the site is built
    Then the category page "web" lists, in order:
      """
      bob/fetch
      """
    And the page for "bob/fetch" links to "/blood-bank/c/web/"
    And the home page links to "/blood-bank/c/web/"
    And the category page "web" shows '<a href="/blood-bank/#categories" aria-current="true">categories</a>'

  @ID-SITE-27
  Scenario: Topics outweigh the description
    Given the listing "carol/jq"
    And the listing "carol/jq" has the description "A CLI for JSON"
    And the listing "carol/jq" has topic "json" and score 50
    When the site is built
    Then the category page "data" lists, in order:
      """
      carol/jq
      """
    And the site has no category page "cli"

  @ID-SITE-28
  Scenario: Nothing matches
    Given the listing "dave/thing"
    And the listing "dave/thing" has the description "Something."
    When the site is built
    Then the category page "other" lists, in order:
      """
      dave/thing
      """

  @ID-CLAIM-16
  Scenario: Claimed category
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has topic "csv" and score 50
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      category = "games"
      """
    When the site is built
    Then the category page "games" lists, in order:
      """
      alice/csv_plus
      """
    And the site has no category page "data"

  Scenario: A repo's packages put it in one category
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/sha"
    And the listing "mizchi/blood_libs/pkgs/aes" has topic "crypto" and score 50
    When the site is built
    Then the category page "crypto" lists, in order:
      """
      mizchi/blood_libs
      """

  @ID-SITE-40
  Scenario: Category in a home list
    Given the listing "bob/fetch"
    And the listing "bob/fetch" has topic "http" and score 50
    When the site is built
    Then the home page shows '<a class="cat" href="/blood-bank/c/web/">Web &amp; networking</a>'
    And the category page "web" does not show 'class="cat"'
