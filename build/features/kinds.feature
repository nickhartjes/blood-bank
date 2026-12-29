Feature: Apps and libraries

  @ID-SITE-29
  Scenario: App
    Given the listing "alice/tool"
    And the listing "alice/tool" is an app
    And the listing "alice/tool" has topic "cli" and score 50
    When the site is built
    Then the category page "cli" shows the kind "app" for "alice/tool"
    And the page for "alice/tool" shows '<span class="kind">app</span>'

  @ID-SITE-30
  Scenario: Library
    Given the listing "bob/csv"
    And the listing "bob/csv" has topic "csv" and score 50
    When the site is built
    Then the category page "data" shows the kind "library" for "bob/csv"
    And the page for "bob/csv" shows '<span class="kind">library</span>'

  @ID-SITE-31
  Scenario: Repo with an app
    Given the listing "carol/suite/pkgs/core"
    And the listing "carol/suite/pkgs/cli"
    And the listing "carol/suite/pkgs/cli" is an app
    And the listing "carol/suite/pkgs/core" has topic "csv" and score 50
    When the site is built
    Then the category page "data" shows the kind "app" for "carol/suite"
    And the page for "carol/suite/pkgs/core" shows '<span class="kind">library</span>'
    And the page for "carol/suite/pkgs/cli" shows '<span class="kind">app</span>'
