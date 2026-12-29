Feature: Repos in lists

  @ID-SITE-21
  Scenario: Repo with several packages
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/sha"
    And the listing "alice/crypto_box"
    And the listing "mizchi/blood_libs/pkgs/aes" has topic "crypto" and score 50
    And the listing "mizchi/blood_libs/pkgs/sha" has topic "crypto" and score 70
    And the listing "alice/crypto_box" has topic "crypto" and score 60
    When the site is built
    Then the tag page "crypto" lists, in order:
      """
      mizchi/blood_libs
      alice/crypto_box
      """
    And the feed has 2 entries
    And the home page shows "3 community packages in 2 repos"

  @ID-SITE-22
  Scenario: Repo page
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/sha"
    When the site is built
    Then the page for "mizchi/blood_libs" links to "/blood-bank/p/mizchi/blood_libs/pkgs/aes/"
    And the page for "mizchi/blood_libs" links to "/blood-bank/p/mizchi/blood_libs/pkgs/sha/"
    And the page for "mizchi/blood_libs/pkgs/aes" shows "One of 2 packages in"
    And the page for "mizchi/blood_libs/pkgs/aes" links to "/blood-bank/p/mizchi/blood_libs/"

  @ID-SITE-23
  Scenario: Root package with others
    Given the listing "alice/tools"
    And the listing "alice/tools/pkgs/extra"
    When the site is built
    Then the page for "alice/tools" shows "Packages in this repo"
    And the page for "alice/tools" links to "/blood-bank/p/alice/tools/pkgs/extra/"
    And the page for "alice/tools" shows "<h1>tools</h1>"

  Scenario: A repo with one nested package is shown as that package
    Given the listings "bob/things/pkgs/only" and "carol/misc"
    And the listing "bob/things/pkgs/only" has topic "misc" and score 50
    And the listing "carol/misc" has topic "misc" and score 40
    When the site is built
    Then the tag page "misc" lists, in order:
      """
      bob/things/pkgs/only
      carol/misc
      """
    And the page for "bob/things/pkgs/only" does not show "One of"

  @ID-SITE-25
  Scenario: First-party packages one by one
    Given the first-party package "http"
    And the first-party package "json"
    When the site is built
    Then the home page links to "/blood-bank/p/anomalyco/blood/pkg/http/"
    And the home page links to "/blood-bank/p/anomalyco/blood/pkg/json/"
    And the home page shows '<span class="badge">first-party</span>'
