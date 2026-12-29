Feature: Claim, edit and report links

  @ID-SITE-15
  Scenario: Claim an unclaimed listing
    Given the listing "alice/csv_plus"
    When the site is built
    Then "Claim this listing" on the page for "alice/csv_plus" opens a new file "data/claims/alice/csv_plus.toml" with the claim template

  Scenario: The claim template for a nested package names its path
    Given the listing "mizchi/blood_libs/pkgs/aes"
    When the site is built
    Then "Claim this listing" on the page for "mizchi/blood_libs/pkgs/aes" opens a new file "data/claims/mizchi/blood_libs.toml" with the claim template

  @ID-SITE-16
  Scenario: Edit a claimed listing
    Given the listing "alice/csv_plus"
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      description = "Fast CSV"
      """
    When the site is built
    Then "Edit this listing" on the page for "alice/csv_plus" opens "https://github.com/nickhartjes/blood-bank/edit/main/data/claims/alice/csv_plus.toml"

  Scenario: Report a listing
    Given the listing "alice/csv_plus"
    When the site is built
    Then the page for "alice/csv_plus" links to "https://github.com/nickhartjes/blood-bank/issues/new?template=report-listing.yml&title=Report%3A%20alice/csv_plus&listing=alice/csv_plus"
