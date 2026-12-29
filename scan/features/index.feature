@only-in-process
Feature: The index
  Scanned listings are stored deterministically, removed only after two confirmed misses,
  and follow a repo when it is renamed.

  @ID-META-11
  Scenario: Nothing changed upstream
    Given the scan found listing "alice/csv" with ID 1 named "csv"
    When the index is encoded twice
    Then both encodings are byte-identical
    And the encoding decodes to the same listings

  @ID-META-12
  Scenario: Repo deleted
    Given the previous index has listing "alice/gone" with ID 7
    When a scan confirms ID 7 is missing
    And another scan confirms ID 7 is missing
    Then "alice/gone" is not in the index
    And "alice/gone" was removed

  Scenario: One miss is not enough
    Given the previous index has listing "alice/gone" with ID 7
    When a scan confirms ID 7 is missing
    Then "alice/gone" is in the index
    And ID 7 has 1 miss

  @ID-META-13
  Scenario: Transient error
    Given the previous index has listing "alice/flaky" with ID 8
    When a scan gets a server error for ID 8
    Then "alice/flaky" is in the index
    And ID 8 has 0 misses

  Scenario: Found again resets the count
    Given the previous index has listing "alice/back" with ID 9
    When a scan confirms ID 9 is missing
    And a scan finds listing "alice/back" with ID 9 named "back"
    Then "alice/back" is in the index
    And ID 9 has 0 misses

  @ID-DISC-06
  Scenario: Renamed repo
    Given the previous index has listing "alice/csv" with ID 42, claim file "data/claims/alice/csv.toml", first seen "2026-12-01T00:00:00Z"
    When a scan finds listing "alice/csv_plus" with ID 42 named "csv"
    Then "alice/csv_plus" is in the index
    And "alice/csv_plus" keeps claim file "data/claims/alice/csv.toml" and first seen "2026-12-01T00:00:00Z"
    And "alice/csv" is not in the index
    And nothing was removed
