Feature: Package pages
  Each listing has a page with everything the index knows about it, claim overrides applied,
  and the command to install it.

  @ID-SITE-01
  Scenario: Visit a package
    Given the listing "alice/csv_plus"
    And the listing "bob/text"
    And the listing "carol/report"
    And the listing "alice/csv_plus" depends on "bob/text"
    And the listing "carol/report" depends on "alice/csv_plus"
    And the listing "bob/text" has topic "csv" and score 90
    And the claim file "data/claims/alice/csv_plus.toml" says:
      """
      [[package]]
      description = "Fast CSV parsing for Blood"
      tags = ["csv", "parsing"]
      homepage = "https://csv-plus.example/"
      """
    When the site is built
    Then the page for "alice/csv_plus" shows:
      """
      <h1>csv_plus</h1>
      <a href="https://github.com/alice/csv_plus">alice/csv_plus</a>
      <p class="description">Fast CSV parsing for Blood</p>
      <li><a href="/blood-bank/t/csv/">csv</a></li><li><span>parsing</span></li>
      <tr><th scope="row">Versions</th><td>v0.1.0</td></tr>
      <tr><th scope="row">License</th><td>MIT</td></tr>
      <tr><th scope="row">Toolchain</th><td>0.0.25</td></tr>
      <tr><th scope="row">Capabilities</th><td>Fs</td></tr>
      <tr><th scope="row">FFI</th><td>no</td></tr>
      <tr><th scope="row">Last commit</th><td>2026-12-19</td></tr>
      <tr><th scope="row">Stars</th><td>3</td></tr>
      <a href="https://csv-plus.example/">https://csv-plus.example/</a>
      <tr><th scope="row">Score</th><td>90 / 100</td></tr>
      <li><a href="/blood-bank/p/bob/text/">text</a></li>
      <li><a href="/blood-bank/p/carol/report/">carol/report</a></li>
      """
    And the page for "alice/csv_plus" does not show "The csv_plus package."

  Scenario: Unlisted dependencies are named, not linked
    Given the listing "alice/csv_plus"
    And the listing "bob/text"
    And the listing "alice/csv_plus" depends on "bob/text"
    And the blocklist says:
      """
      blocked = ["bob"]
      """
    When the site is built
    Then the page for "alice/csv_plus" shows "<li>text</li>"

  @ID-SITE-02
  Scenario: Score hints
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has no license
    When the site is built
    Then the page for "alice/csv_plus" shows "Adding a license would raise this listing&#39;s score by 25."
    And the page for "alice/csv_plus" shows "Claiming this listing would raise its score by 10."

  @ID-SITE-03
  Scenario: Tagged root package
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has newest version "v0.2.0"
    When the site is built
    Then the install command for "alice/csv_plus" is "blood pkg add github:alice/csv_plus@v0.2.0"

  @ID-SITE-04
  Scenario: Nested untagged package
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the listing "mizchi/blood_libs/pkgs/aes" has no versions and latest commit "89abcdef0123456789abcdef0123456789abcdef"
    When the site is built
    Then the install command for "mizchi/blood_libs/pkgs/aes" is "blood pkg add github:mizchi/blood_libs@89abcdef0123456789abcdef0123456789abcdef --path pkgs/aes"

  @ID-SITE-06
  Scenario: First-party package
    Given the first-party package "http"
    When the site is built
    Then the install command for "anomalyco/blood/pkg/http" is "blood pkg add http"
    And the page for "anomalyco/blood/pkg/http" shows '<span class="badge">first-party</span>'

  Scenario: A nested package shows its repo's description as the repo's
    Given the listing "mizchi/blood_libs/pkgs/aes"
    When the site is built
    Then the page for "mizchi/blood_libs/pkgs/aes" shows '<p class="description">Part of mizchi/blood_libs: The aes package.</p>'

  Scenario: A claimed description for a nested package is shown as it is
    Given the listing "mizchi/blood_libs/pkgs/aes"
    And the claim file "data/claims/mizchi/blood_libs.toml" says:
      """
      [[package]]
      path = "pkgs/aes"
      description = "AES for Blood"
      """
    When the site is built
    Then the page for "mizchi/blood_libs/pkgs/aes" shows '<p class="description">AES for Blood</p>'
