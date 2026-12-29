@only-in-process
Feature: Exclusions and first-party packages

  @ID-DISC-13
  Scenario: First-party package listed
    Given a genuine package "http" at "anomalyco/blood/pkg/http"
    When it is judged
    Then it is listed as first-party

  @ID-DISC-14
  Scenario: Vendored first-party package
    Given the first-party package "md" lives at "pkg/md"
    And a genuine package "md" at "someone/app/pkg/md"
    And the listing has a tagged repo
    When it is judged
    Then it is excluded as "vendored"

  Scenario: Claimed vendored copy is listed
    Given the first-party package "md" lives at "pkg/md"
    And a genuine package "md" at "someone/md_fork/pkg/md"
    And the listing is claimed
    When it is judged
    Then it is listed

  @ID-DISC-15
  Scenario: Blocklisted owner
    Given the blocklist names "spammer"
    And a genuine package "x" at "Spammer/pkg"
    When it is judged
    Then it is excluded as "blocked"

  Scenario: Blocklisted repo
    Given the blocklist names "alice/old"
    And a genuine package "old" at "alice/old"
    When it is judged
    Then it is excluded as "blocked"

  @ID-DISC-16
  Scenario: Unclaimed fork
    Given a genuine package "csv" at "bob/csv"
    And the repo is a fork
    When it is judged
    Then it is excluded as "unclaimed fork"

  @ID-DISC-17
  Scenario: Archived repo
    Given a genuine package "csv" at "alice/csv"
    And the repo is archived
    When it is judged
    Then it is listed and marked archived

  Scenario: Blood Bank itself is never listed
    Given a genuine package "core" at "nickhartjes/blood-bank/core"
    And the listing is claimed
    When it is judged
    Then it is excluded as "self"
