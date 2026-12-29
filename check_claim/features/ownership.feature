@only-in-process
Feature: Ownership check
  A claim change passes only when its author owns the repo or is a public member of the
  owning organisation. Anything else, including a failed lookup, needs a maintainer.

  @ID-CLAIM-05
  Scenario: Owner claims own repo
    Given user "alice" opens a pull request
    And GitHub says "alice/csv_plus" is owned by user "alice"
    And "alice/csv_plus" has a Blood package at the root
    And the pull request changes the claim for "alice/csv_plus"
    When the claim check runs
    Then the check passes

  @ID-CLAIM-06
  Scenario: Stranger edits a claim
    Given user "mallory" opens a pull request
    And GitHub says "alice/csv_plus" is owned by user "alice"
    And "alice/csv_plus" has a Blood package at the root
    And the pull request changes the claim for "alice/csv_plus"
    When the claim check runs
    Then the check fails, explaining that a maintainer must review
    And the report says "mallory does not own alice/csv_plus"

  @ID-CLAIM-07
  Scenario: Org member
    Given user "bob" opens a pull request
    And GitHub says "acme/http_extra" is owned by org "acme"
    And "bob" is a public member of "acme"
    And "acme/http_extra" has a Blood package at the root
    And the pull request changes the claim for "acme/http_extra"
    When the claim check runs
    Then the check passes

  Scenario: Not an org member
    Given user "mallory" opens a pull request
    And GitHub says "acme/http_extra" is owned by org "acme"
    And "mallory" is not a public member of "acme"
    And "acme/http_extra" has a Blood package at the root
    And the pull request changes the claim for "acme/http_extra"
    When the claim check runs
    Then the check fails, explaining that a maintainer must review

  @ID-CLAIM-08
  Scenario: Stranger deletes a claim
    Given user "mallory" opens a pull request
    And GitHub says "alice/csv_plus" is owned by user "alice"
    And the pull request deletes "data/claims/alice/csv_plus.toml"
    When the claim check runs
    Then the check fails, explaining that a maintainer must review

  @ID-CLAIM-09
  Scenario: Ownership lookup unavailable
    Given user "alice" opens a pull request
    And GitHub is rate-limited
    And the pull request changes the claim for "alice/csv_plus"
    When the claim check runs
    Then the check fails, explaining that a maintainer must review
    And the report says "could not check"

  Scenario: Only the owner lookup fails
    Given user "alice" opens a pull request
    And "alice/csv_plus" has a Blood package at the root
    And GitHub can't say who owns "alice/csv_plus"
    And the pull request changes the claim for "alice/csv_plus"
    When the claim check runs
    Then the check fails, explaining that a maintainer must review
    And the report says "could not check who owns alice/csv_plus"
