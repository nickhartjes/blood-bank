@only-in-process
Feature: Listing identity
  A listing is a host, a lower-cased owner and repo, and the folder holding its package.blood.

  @ID-DISC-04
  Scenario: Monorepo with nested packages
    Given code search finds "owner/repo" file "package.blood"
    And code search finds "owner/repo" file "pkgs/aes/package.blood"
    When the candidates are merged
    Then the candidates are "owner/repo, owner/repo/pkgs/aes"

  @ID-DISC-05
  Scenario: Case-insensitive identity
    Given code search finds "Alice/CSV_Plus" file "package.blood"
    And the seed list names "alice/csv_plus"
    When the candidates are merged
    Then the candidates are "alice/csv_plus"
