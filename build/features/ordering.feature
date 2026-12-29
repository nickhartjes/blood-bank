Feature: Ties in lists

  @ID-SITE-32
  Scenario: Equal scores
    Given the listings "bob/alpha" and "bob/zeta"
    And the listing "bob/alpha" has topic "http" and score 50
    And the listing "bob/zeta" has topic "http" and score 50
    And the listing "bob/zeta" has 40 stars
    When the site is built
    Then the category page "web" lists, in order:
      """
      bob/zeta
      bob/alpha
      """
    And the category page "web" shows '2 entries, <span class="order">best score first, then most stars</span>.'

  @ID-SITE-33
  Scenario: Same first-seen day
    Given the listings "bob/alpha" and "bob/zeta"
    And the listing "bob/zeta" has 40 stars
    When the site is built
    Then the newly listed list starts with "bob/zeta"

  @ID-SITE-35
  Scenario: Rows carry their sort keys
    Given the listing "bob/zeta"
    And the listing "bob/zeta" has topic "http" and score 50
    And the listing "bob/zeta" has 40 stars
    When the site is built
    Then the category page "web" shows '<li data-key="bob/zeta" data-score="50" data-stars="40" data-updated="'
    And the category page "web" shows 'data-name="zeta">'
    And the category page "web" shows '<div class="sort" hidden>'
    And the category page "web" shows '<button type="button" data-sort="stars" aria-pressed="false">stars</button>'

  @ID-SITE-36
  Scenario: Stars in a row
    Given the listings "bob/alpha" and "bob/zeta"
    And the listing "bob/alpha" has topic "http" and score 50
    And the listing "bob/zeta" has topic "http" and score 50
    And the listing "bob/zeta" has 40 stars
    And the listing "bob/alpha" has 0 stars
    When the site is built
    Then the category page "web" shows the stars "40 stars" for "bob/zeta"
    And the category page "web" shows no stars for "bob/alpha"

  @only-binary @ID-SITE-34
  Scenario: Order by stars
    Given the listings "bob/alpha" and "bob/zeta"
    And the listing "carol/mid"
    And the listing "bob/alpha" has topic "http" and score 90
    And the listing "bob/zeta" has topic "http" and score 50
    And the listing "carol/mid" has topic "http" and score 50
    And the listing "bob/zeta" has 40 stars
    When the build program runs with site URL "https://example.github.io/blood-bank/"
    And a visitor orders the category page "web" by "stars"
    Then the results are, in order:
      """
      bob/zeta
      bob/alpha
      carol/mid
      """

  Scenario: First-party packages show no stars
    Given the first-party package "http"
    And the listing "anomalyco/blood/pkg/http" has topic "http" and score 50
    And the listing "anomalyco/blood/pkg/http" has 22000 stars
    When the site is built
    Then the category page "web" shows no stars for "anomalyco/blood/pkg/http"
    And the category page "web" shows 'data-stars="0"'

  @ID-SITE-41
  Scenario: Most starred
    Given the listings "bob/alpha" and "bob/zeta"
    And the listing "carol/mid"
    And the first-party package "http"
    And the listing "bob/zeta" has 40 stars
    And the listing "carol/mid" has 7 stars
    And the listing "bob/alpha" has 0 stars
    When the site is built
    Then the home page's "Most starred" list is, in order:
      """
      bob/zeta
      carol/mid
      """
