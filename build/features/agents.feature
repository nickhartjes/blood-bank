Feature: Machine-readable directory
  AI agents and scripts read the same directory as static JSON and llms.txt.

  @ID-SITE-37
  Scenario: llms.txt
    Given the listing "bob/fetch"
    And the listing "bob/fetch" has topic "http" and score 50
    When the site is built
    Then the site file "llms.txt" contains "# Blood Bank"
    And the site file "llms.txt" contains "not affiliated with Anomaly"
    And the site file "llms.txt" contains "blood pkg add"
    And the site file "llms.txt" contains "(https://example.github.io/blood-bank/c/web/index.json)"
    And the home page links to "/blood-bank/llms.txt"

  @ID-SITE-38
  Scenario: Package JSON
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has newest version "v0.2.0"
    When the site is built
    Then the site file "p/alice/csv_plus/index.json" contains '"install":"blood pkg add github:alice/csv_plus@v0.2.0"'
    And the site file "p/alice/csv_plus/index.json" contains '"page":"https://example.github.io/blood-bank/p/alice/csv_plus/"'
    And the site file "p/alice/csv_plus/index.json" contains '"kind":"library"'
    And the page for "alice/csv_plus" shows '<link rel="alternate" type="application/json" href="/blood-bank/p/alice/csv_plus/index.json">'

  @ID-SITE-39
  Scenario: Category JSON
    Given the listing "bob/fetch"
    And the listing "bob/fetch" has topic "http" and score 50
    When the site is built
    Then the site file "c/web/index.json" contains '"key":"bob/fetch"'
    And the site file "c/web/index.json" contains '"json":"https://example.github.io/blood-bank/p/bob/fetch/index.json"'
    And the category page "web" shows '<link rel="alternate" type="application/json" href="/blood-bank/c/web/index.json">'

  Scenario: A repo's packages have a repo JSON
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/sha"
    When the site is built
    Then the site file "p/mizchi/blood_libs/index.json" contains '"json":"https://example.github.io/blood-bank/p/mizchi/blood_libs/pkgs/aes/index.json"'
    And the site file "p/mizchi/blood_libs/pkgs/sha/index.json" contains '"install":"blood pkg add github:mizchi/blood_libs@'
