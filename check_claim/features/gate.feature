@only-binary
Feature: Pull requests touch data only
  The check reads the pull request with git and refuses any change outside the claim and seed
  files, any symlink, and any path with "..".

  @ID-CLAIM-03
  Scenario: Claim with a code change
    Given a pull request that edits "data/claims/alice/csv_plus.toml" and "core/score.blood"
    When the claim check program runs for "alice"
    Then the program fails
    And its output says "core/score.blood is outside data/claims/ and data/seeds.toml"

  @ID-CLAIM-04
  Scenario: Symlinked claim
    Given a pull request that adds "data/claims/alice/x.toml" as a symlink
    When the claim check program runs for "alice"
    Then the program fails
    And its output says "data/claims/alice/x.toml is a symlink"

  Scenario: A claim change reaches the ownership check
    Given a pull request that edits "data/claims/alice/csv_plus.toml"
    When the claim check program runs for "alice"
    Then the program fails
    And its output says "could not check"
