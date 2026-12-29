@only-in-process
Feature: Discovery sources
  Candidates come from code search, topics, seeds, claims and dependency edges, merged without duplicates.

  @ID-DISC-01
  Scenario: Same package found by two sources
    Given code search finds "alice/csv_plus" file "package.blood"
    And the seed list names "alice/csv_plus"
    When the candidates are merged
    Then the candidates are "alice/csv_plus"
    And candidate "alice/csv_plus" came from "code search, seed"

  @ID-DISC-02
  Scenario: Package found through a dependency
    Given an indexed package declares a Git dependency on "https://github.com/a/b"
    When the candidates are merged
    Then the candidates are "a/b"
    And candidate "a/b" came from "dependency"

  Scenario: Dependency on a nested package keeps its path
    Given an indexed package declares a Git dependency on "https://github.com/a/b.git" at path "pkgs/aes"
    When the candidates are merged
    Then the candidates are "a/b/pkgs/aes"

  Scenario: Dependencies outside GitHub are not candidates
    Given an indexed package declares a Git dependency on "https://gitlab.com/a/b"
    When the candidates are merged
    Then there are no candidates

  @ID-DISC-03
  Scenario: Claimed fork is discovered
    Given a claim file names "carol/fork_of_csv"
    When the candidates are merged
    Then the candidates are "carol/fork_of_csv"
    And candidate "carol/fork_of_csv" came from "claim"
