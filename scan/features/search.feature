@only-in-process
Feature: Searching for package.blood files
  Code search returns at most 1,000 results for one query, so the scan splits a query by file
  size, then by content, until each part fits. What still doesn't fit is reported.

  @ID-DISC-18
  Scenario: A query that can't be narrowed
    Given code search reports 1500 results for every query
    When the scan searches sizes 7 to 8
    Then 4 queries are listed as possibly incomplete
    And "filename:package.blood size:7..7 NOT deps" is listed as possibly incomplete

  Scenario: Splitting a query keeps every result
    Given code search reports 1200 results for sizes 0 to 1
    And code search finds "a/one" for sizes 0 to 0
    And code search finds "b/two" for sizes 1 to 1
    When the scan searches sizes 0 to 1
    Then no query is listed as possibly incomplete
    And the search found "a/one, b/two"
