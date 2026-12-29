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
    And the category page "web" shows "2 entries, best score first, then most stars."

  @ID-SITE-33
  Scenario: Same first-seen day
    Given the listings "bob/alpha" and "bob/zeta"
    And the listing "bob/zeta" has 40 stars
    When the site is built
    Then the newly listed list starts with "bob/zeta"
