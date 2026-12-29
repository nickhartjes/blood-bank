@only-in-process
Feature: Reading package.blood
  Only genuine Blood packages are accepted, and their facts are recorded.

  @ID-DISC-11
  Scenario: Valid package
    Given the package.blood file:
      """
      Package { name: "csv_plus" version: "0.1.0" }
      """
    When it is read
    Then it is accepted with name "csv_plus"

  @ID-DISC-10
  Scenario: Unrelated file with the same name
    Given the package.blood file:
      """
      name = "csv"
      version = "1.0"
      """
    When it is read
    Then it is rejected

  @ID-DISC-12
  Scenario: Oversized manifest
    Given a package.blood file of 70000 bytes
    When it is read
    Then it is rejected

  @ID-META-01
  Scenario: Capabilities recorded
    Given the package.blood file:
      """
      Package { name: "a" caps: [.Fs, .Net] toolchain: "0.0.25" }
      """
    When it is read
    Then its caps are "Fs, Net"
    And its toolchain is "0.0.25"

  @ID-META-02
  Scenario: Dependency without a source
    Given the package.blood file:
      """
      Package { name: "a" deps: [Dep { name: "regex" }] }
      """
    When it is read
    Then it is accepted with name "a"
    And dependency "regex" is an unresolved name
