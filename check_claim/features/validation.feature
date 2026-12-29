@only-in-process
Feature: Claim validation
  Claim files must be valid TOML that follows the claim rules and names a genuine package.
  Every error is reported with its file and line.

  Background:
    Given user "alice" opens a pull request
    And GitHub says "alice/csv_plus" is owned by user "alice"
    And "alice/csv_plus" has a Blood package at the root

  @ID-CLAIM-10
  Scenario: Bad tag
    Given the pull request changes "data/claims/alice/csv_plus.toml":
      """
      [[package]]
      tags = ["csv", "Web Stuff!"]
      """
    When the claim check runs
    Then the check fails
    And the report says 'data/claims/alice/csv_plus.toml:2: tag "Web Stuff!" must be lowercase kebab-case'

  @ID-CLAIM-11
  Scenario: Non-http homepage
    Given the pull request changes "data/claims/alice/csv_plus.toml":
      """
      [[package]]
      homepage = "javascript:alert(1)"
      """
    When the claim check runs
    Then the check fails
    And the report says "homepage must start with https:// or http://"

  Scenario: Too many tags
    Given the pull request changes "data/claims/alice/csv_plus.toml":
      """
      [[package]]
      tags = ["a", "b", "c", "d", "e", "f", "g", "h", "i"]
      """
    When the claim check runs
    Then the check fails
    And the report says "at most 8 tags, found 9"

  Scenario: Description too long
    Given the pull request changes "data/claims/alice/csv_plus.toml" with a description of 201 characters
    When the claim check runs
    Then the check fails
    And the report says "description is 201 characters; the limit is 200"

  Scenario: A claimed path with no package
    Given "alice/csv_plus" has no Blood package at "pkgs/ghost"
    And the pull request changes "data/claims/alice/csv_plus.toml":
      """
      [[package]]
      path = "pkgs/ghost"
      description = "Nothing here"
      """
    When the claim check runs
    Then the check fails
    And the report says "no Blood package at alice/csv_plus/pkgs/ghost"

  Scenario: A claim for a repo that doesn't exist
    Given GitHub has no repo "alice/nope"
    And the pull request changes "data/claims/alice/nope.toml":
      """
      [[package]]
      description = "Gone"
      """
    When the claim check runs
    Then the check fails
    And the report says "no Blood package at alice/nope"

  @ID-CLAIM-17
  Scenario: Unknown category
    Given the pull request changes "data/claims/alice/csv_plus.toml":
      """
      [[package]]
      category = "toys"
      """
    When the claim check runs
    Then the check fails
    And the report says 'category "toys" is not one of: ai, web, cli, data, databases, graphics, games, crypto, audio, systems, devtools, apps, other'
