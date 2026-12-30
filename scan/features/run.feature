@only-binary
Feature: Running a scan
  The scan program reads the index, scans GitHub, and replaces the index only when the whole
  scan succeeded.

  Scenario: A discovery scan writes the index
    Given GitHub has repo "alice/csv" with ID 1 and tags "v1.0.0"
    And "alice/csv" has package "csv" at the root with a README
    And GitHub has repo "bob/mono" with ID 2 and tags "v0.1.0"
    And "bob/mono" has package "mono" at the root
    And "bob/mono" has package "aes" at "pkgs/aes"
    And "bob/mono" has package "fixture" at "tests/fixture"
    When the scan runs with discovery
    Then the scan succeeds
    And the index holds:
      """
      packages/alice/csv/@root.json
      packages/bob/mono/@root.json
      packages/bob/mono/pkgs%2Faes.json
      state.json
      """
    And listing "alice/csv" has score 65 and README "README.md"
    And listing "bob/mono/pkgs/aes" has versions "v0.1.0"
    And the scan summary says "excluded fixture: 1"

  Scenario: A refresh keeps listings that are still there
    Given the index holds listing "alice/csv" with ID 1
    And GitHub has repo "alice/csv" with ID 1 and tags "v1.0.0"
    And "alice/csv" has package "csv" at the root
    When the scan runs without discovery
    Then the scan succeeds
    And listing "alice/csv" has score 40 and no README

  @ID-DISC-19
  Scenario: Rate limit mid-scan
    Given the index holds listing "alice/csv" with ID 1
    And GitHub has repo "alice/csv" with ID 1 and tags "v1.0.0"
    And "alice/csv" has package "csv" at the root
    And GitHub answers the facts query with a rate limit
    When the scan runs with discovery
    Then the scan fails naming "rate limit"
    And the index is unchanged

  Scenario: Seeds, claims and the blocklist come from the data folder
    Given the data folder seeds "carol/yaml"
    And the data folder has a claim for "carol/yaml"
    And the data folder blocks "spam"
    And GitHub has repo "carol/yaml" with ID 3 and tags "v2.0.0"
    And "carol/yaml" has package "yaml" at the root
    And GitHub has repo "spam/junk" with ID 4 and tags ""
    And "spam/junk" has package "junk" at the root
    When the scan runs with discovery
    Then the scan succeeds
    And listing "carol/yaml" has claim file "data/claims/carol/yaml.toml"
    And the index holds:
      """
      packages/carol/yaml/@root.json
      state.json
      """
    And the scan summary says "excluded blocked: 1"

  @ID-SITE-05
  Scenario: Package added after the newest tag
    Given GitHub has repo "bob/mono" with ID 2 and tags "v1.0.0"
    And "bob/mono" has package "mono" at the root
    And "bob/mono" has package "aes" at "pkgs/aes"
    And "bob/mono" package "aes" was added after its newest tag
    When the scan runs with discovery
    Then the scan succeeds
    And listing "bob/mono" installs with "blood pkg add github:bob/mono@v1.0.0"
    And listing "bob/mono/pkgs/aes" installs with "blood pkg add github:bob/mono@0123456789abcdef0123456789abcdef01234567 --path pkgs/aes"

  @ID-DISC-21
  Scenario: Unchanged repo
    Given the index holds listing "alice/csv" with ID 1 at commit "current", with README "# kept"
    And GitHub has repo "alice/csv" with ID 1 and tags ""
    And "alice/csv" has package "csv" at the root with a README
    When the scan runs without discovery
    Then the scan succeeds
    And listing "alice/csv" has 3 stars and README text "# kept"
    And the scan summary says "1 unchanged listing reused"

  @ID-DISC-22
  Scenario: Repo with a new commit
    Given the index holds listing "alice/csv" with ID 1 at commit "older", with README "# kept"
    And GitHub has repo "alice/csv" with ID 1 and tags ""
    And "alice/csv" has package "csv" at the root with a README
    When the scan runs without discovery
    Then the scan succeeds
    And listing "alice/csv" has 3 stars and README text "# csv"
    And the scan summary says "0 unchanged listings reused"

  Scenario: Unchanged repo with a new version tag
    Given the index holds listing "alice/csv" with ID 1 at commit "current", with README "# kept"
    And GitHub has repo "alice/csv" with ID 1 and tags "v1.0.0"
    And "alice/csv" has package "csv" at the root with a README
    When the scan runs without discovery
    Then the scan succeeds
    And listing "alice/csv" has versions "v1.0.0"
    And listing "alice/csv" has 3 stars and README text "# kept"

  @ID-DISC-24
  Scenario: Package one folder down in a repo found by its topic
    Given GitHub has repo "dana/tools" with ID 5 and tags ""
    And "dana/tools" has package "net" at "net"
    And "dana/tools" has package "deep" at "a/b"
    And "dana/tools" is found only by its topic
    When the scan runs with discovery
    Then the scan succeeds
    And the index holds:
      """
      packages/dana/tools/net.json
      state.json
      """

  Scenario: A refresh keeps a nested listing whose dependents it can't see
    Given the index holds listing "bob/mono" at "pkgs/aes" with ID 2 at the current commit
    And GitHub has repo "bob/mono" with ID 2 and tags ""
    And "bob/mono" has package "mono" at the root
    And "bob/mono" has package "aes" at "pkgs/aes"
    When the scan runs without discovery
    Then the scan succeeds
    And the index holds:
      """
      packages/bob/mono/@root.json
      packages/bob/mono/pkgs%2Faes.json
      state.json
      """
    And the scan summary says "2 listed"

  Scenario: A refresh keeps a nested listing after its repo is renamed
    Given the index holds listing "stephen/tools" at "framework/place" with ID 7 at the current commit
    And GitHub has repo "horton/tools" with ID 7 and tags ""
    And "horton/tools" was renamed from "stephen/tools"
    And "horton/tools" has package "tools" at the root
    And "horton/tools" has package "place" at "framework/place"
    When the scan runs without discovery
    Then the scan succeeds
    And the index holds:
      """
      packages/horton/tools/@root.json
      packages/horton/tools/framework%2Fplace.json
      state.json
      """
