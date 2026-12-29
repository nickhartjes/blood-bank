Feature: READMEs on package pages
  READMEs of licensed repos are rendered safely, with relative links pointed at GitHub. Others
  are only linked.

  @ID-SITE-07
  Scenario: Script in README
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has a README:
      """
      # csv_plus

      <script>alert(1)</script>
      """
    When the site is built
    Then the README on the page for "alice/csv_plus" has no "script" element
    And the README on the page for "alice/csv_plus" shows "&lt;script&gt;alert(1)&lt;/script&gt;"

  @ID-SITE-08
  Scenario: Hostile markup and links
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has a README:
      """
      <svg onload=x>
      <base href=//evil>
      <meta http-equiv=refresh content='0;url=//evil'>
      <form action=//evil><input name=q></form>

      [click](&#106;avascript:x) and [again](javascript:alert(1)) and ![img](javascript:y)
      """
    When the site is built
    Then the README on the page for "alice/csv_plus" has no "svg" element
    And the README on the page for "alice/csv_plus" has no "base" element
    And the README on the page for "alice/csv_plus" has no "meta" element
    And the README on the page for "alice/csv_plus" has no "form" element
    And the README on the page for "alice/csv_plus" has no "input" element
    And the page for "alice/csv_plus" has no element with attribute "onload"
    And the page for "alice/csv_plus" has no link to a "javascript:" URL

  @ID-SITE-09
  Scenario: Relative image
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has a README:
      """
      ![logo](docs/logo.png) See [the guide](docs/guide.md).
      """
    When the site is built
    Then the page for "alice/csv_plus" links to "https://raw.githubusercontent.com/alice/csv_plus/main/docs/logo.png"
    And the page for "alice/csv_plus" links to "https://github.com/alice/csv_plus/blob/main/docs/guide.md"

  @ID-SITE-10
  Scenario: Unlicensed repo
    Given the listing "alice/csv_plus"
    And the listing "alice/csv_plus" has no license
    When the site is built
    Then the page for "alice/csv_plus" shows no README content
    And the page for "alice/csv_plus" shows "This repo has no detected license, so its README isn't copied here."
    And the page for "alice/csv_plus" links to "https://github.com/alice/csv_plus/blob/main/README.md"
