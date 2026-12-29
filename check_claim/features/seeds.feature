@only-in-process
Feature: Adding a missing package
  Anyone can add a repo to the seed list; the check accepts it only if the repo holds a genuine
  package.blood.

  @ID-CLAIM-12
  Scenario: Seed a real package
    Given user "dave" opens a pull request
    And "carol/blood_yaml" has a Blood package at the root
    And the pull request changes "data/seeds.toml":
      """
      [[seed]]
      repo = "carol/blood_yaml"
      """
    When the claim check runs
    Then the check passes
    And the report says "carol/blood_yaml: Blood package found"

  @ID-CLAIM-13
  Scenario: Seed a non-package
    Given user "dave" opens a pull request
    And "carol/notes" has no Blood package at the root
    And the pull request changes "data/seeds.toml":
      """
      [[seed]]
      repo = "carol/notes"
      """
    When the claim check runs
    Then the check fails
    And the report says "no Blood package found in carol/notes"

  Scenario: Seeds already on the list are not checked again
    Given user "dave" opens a pull request
    And "carol/blood_yaml" has a Blood package at the root
    And the seed list on the base branch is:
      """
      [[seed]]
      repo = "old/one"
      """
    And the pull request changes "data/seeds.toml":
      """
      [[seed]]
      repo = "old/one"

      [[seed]]
      repo = "carol/blood_yaml"
      """
    When the claim check runs
    Then the check passes
