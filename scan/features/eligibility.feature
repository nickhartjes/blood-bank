@only-in-process
Feature: Which packages are listed
  Root packages are listed; nested ones only when tagged, seeded, claimed or depended on.

  @ID-DISC-07
  Scenario: Untagged nested package
    Given a genuine package "engine" at "owner/repo/engine"
    When it is judged
    Then it is excluded as "not eligible"

  Scenario: Root package is listed
    Given a genuine package "csv_plus" at "alice/csv_plus"
    When it is judged
    Then it is listed

  Scenario Outline: Nested package with a reason to list it
    Given a genuine package "aes" at "owner/repo/pkgs/aes"
    And the listing <reason>
    When it is judged
    Then it is listed

    Examples:
      | reason             |
      | has a tagged repo  |
      | is seeded          |
      | is claimed         |
      | has a dependent    |

  @ID-DISC-25
  Scenario: Untagged package in a repo with no root package
    Given a genuine package "net" at "dana/tools/net"
    And the repo has no root package
    When it is judged
    Then it is listed

  Scenario: A test fixture is excluded even with no root package
    Given a genuine package "demo" at "dana/tools/tests/demo"
    And the repo has no root package
    When it is judged
    Then it is excluded as "fixture"

  @ID-DISC-26
  Scenario: Nested package that is already listed
    Given a genuine package "engine" at "owner/repo/engine"
    And the listing was listed before
    When it is judged
    Then it is listed

  @ID-DISC-08
  Scenario: Nested package someone depends on
    Given a genuine package "aes" at "a/b/pkgs/aes"
    And the listing has a dependent
    When it is judged
    Then it is listed

  @ID-DISC-09
  Scenario: Test fixture
    Given a genuine package "demo" at "owner/repo/tests/fixtures/demo"
    And the listing has a tagged repo
    When it is judged
    Then it is excluded as "fixture"

  @ID-DISC-20
  Scenario: Experiments folder
    Given a genuine package "arena" at "owner/repo/experiments/arena"
    And the listing has a tagged repo
    When it is judged
    Then it is excluded as "fixture"

  Scenario: Run outputs in a repo with no root package
    Given a genuine package "ws" at "owner/study/results/full/run-1/ws"
    And the repo has no root package
    When it is judged
    Then it is excluded as "fixture"

  Scenario: Exercises stay excluded after they were listed
    Given a genuine package "quiz1" at "owner/learn/exercises/08_quiz/quiz1"
    And the repo has no root package
    And the listing was listed before
    When it is judged
    Then it is excluded as "fixture"

  Scenario: A package named like a scratch folder is still listed
    Given a genuine package "bench" at "owner/repo/pkgs/bench"
    And the listing has a tagged repo
    When it is judged
    Then it is listed

  Scenario: Claimed test fixture
    Given a genuine package "demo" at "owner/repo/tests/fixtures/demo"
    And the listing is claimed
    When it is judged
    Then it is listed
