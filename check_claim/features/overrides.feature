@only-in-process
Feature: Claim overrides
  A claim file sets what the site shows for a listing, and can hide it.

  @ID-CLAIM-01
  Scenario: Claimed description
    Given the index has "alice/csv_plus" with description "CSV from GitHub"
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      description = "Fast CSV parsing"
      tags = ["csv", "parsing"]
      """
    When the site's listings are prepared
    Then "alice/csv_plus" is shown with description "Fast CSV parsing"
    And "alice/csv_plus" is shown with tags "csv, parsing"

  @ID-CLAIM-02
  Scenario: Hidden by owner
    Given the index has "alice/csv_plus" with description "CSV from GitHub"
    And the index has "bob/yaml" with description "YAML"
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      hidden = true
      """
    When the site's listings are prepared
    Then "alice/csv_plus" is not shown
    And "bob/yaml" is shown with description "YAML"
