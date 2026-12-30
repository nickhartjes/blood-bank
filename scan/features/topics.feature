@only-in-process
Feature: Searching repo topics
  Most Blood repos carry a topic such as `blood-lang`, and many are not in code search yet.
  Repo search also returns at most 1,000 results, so a topic with more repos is searched again
  by creation date, split in halves until each part fits.

  @ID-DISC-23
  Scenario: A topic with more repos than one search returns
    Given repo search reports 1500 repos for topic "blood-lang"
    And repo search finds "a/one" for topic "blood-lang" created "2026-12-01" to "2026-12-02"
    And repo search finds "b/two" for topic "blood-lang" created "2026-12-03" to "2026-12-04"
    When the scan searches topic "blood-lang" for repos created "2026-12-01" to "2026-12-04"
    Then the topic search lists no query as possibly incomplete
    And the topic search found "a/one, b/two"

  Scenario: A single day with more repos than one search returns
    Given repo search reports 1500 repos for topic "blood-lang"
    And repo search reports 1200 repos for topic "blood-lang" created "2026-12-01" to "2026-12-01"
    And repo search reports 0 repos for topic "blood-lang" created "2026-12-02" to "2026-12-02"
    When the scan searches topic "blood-lang" for repos created "2026-12-01" to "2026-12-02"
    Then the topic search lists "topic:blood-lang created:2026-12-01..2026-12-01" as possibly incomplete
