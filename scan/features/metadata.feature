@only-in-process
Feature: Package facts
  Versions, dependents, README choice and the quality score.

  @ID-META-04
  Scenario: Semver ordering
    Given the repo has tags "v0.9.0, nightly, v0.10.0"
    When the versions of root package "x" are worked out
    Then the versions are "v0.10.0, v0.9.0"

  Scenario: Pre-releases sort below their release
    Given the repo has tags "1.0.0-rc.1, 1.0.0, 0.9.0"
    When the versions of root package "x" are worked out
    Then the versions are "1.0.0, 1.0.0-rc.1, 0.9.0"

  @ID-META-05
  Scenario: Package-prefixed tags
    Given the repo has tags "aes-v0.2.0, core-v1.0.0, v3.0.0"
    When the versions of nested package "aes" are worked out
    Then the versions are "aes-v0.2.0"

  Scenario: Nested package without prefixed tags uses the repo's tags
    Given the repo has tags "v3.0.0, core-v1.0.0"
    When the versions of nested package "aes" are worked out
    Then the versions are "v3.0.0"

  @ID-META-06
  Scenario: Two packages depend on one library
    Given listing "a/l" named "l"
    And listing "a/x" named "x" depends on Git "https://github.com/a/l"
    And listing "b/y" named "y" depends on Git "https://github.com/a/l.git"
    When dependents are computed
    Then "a/l" has dependents "a/x, b/y"

  @ID-META-07
  Scenario: Dependents of a first-party package
    Given first-party listing "http"
    And listing "a/x" named "x" depends on Blood package "http"
    When dependents are computed
    Then "anomalyco/blood/pkg/http" has dependents "a/x"

  Scenario: Workspace siblings count as dependents
    Given listing "a/mono/core" named "core"
    And listing "a/mono/app" named "app" depends on workspace member "core"
    When dependents are computed
    Then "a/mono/core" has dependents "a/mono/app"

  Scenario: Path dependencies within a repo count as dependents
    Given listing "a/mono/pkgs/aes" named "aes"
    And listing "a/mono/app" named "app" depends on path "../pkgs/aes"
    When dependents are computed
    Then "a/mono/pkgs/aes" has dependents "a/mono/app"

  @ID-META-08
  Scenario: Complete package
    Given a listing with a README, a license, a version, a claim, and its latest commit on "2026-12-20T10:00:00Z"
    When it is scored on "2026-12-29T00:00:00Z"
    Then its score is 100

  @ID-META-09
  Scenario: Bare package
    Given a listing with nothing, and its latest commit on "2020-01-01T00:00:00Z"
    When it is scored on "2026-12-29T00:00:00Z"
    Then its score is 0

  @ID-META-10
  Scenario: Stale commit
    Given a listing with a README, a license, a version, a claim, and its latest commit on "2026-12-01T00:00:00Z"
    When it is scored on "2027-07-01T00:00:00Z"
    Then its score is 80
    And it is missing "recent commit"

  @ID-META-03
  Scenario: Nested package README
    Given the repo has files "README.md, pkgs/aes/README.md, pkgs/aes/package.blood"
    When the README for "pkgs/aes" is chosen
    Then the README is "pkgs/aes/README.md"

  Scenario: Nested package without a README
    Given the repo has files "README.md, engine/package.blood"
    When the README for "engine" is chosen
    Then there is no README

  Scenario: Root README in any common spelling
    Given the repo has files "readme.markdown, package.blood"
    When the README for "" is chosen
    Then the README is "readme.markdown"
