# frozen_string_literal: true

require "test_helper"
require "support/zero_line_test_case"

class ReleaseCommandZeroLineTest < ZeroLineTestCase
  def test_releases_a_patch_from_a_0_11_line
    run_line("v0.11.2")

    assert_equal([["v0.11.2", "### Fixed\n\n#{PatchChangelog::VOID}\n", false]],
                 github.published.map { [it.tag, it.notes, it.latest?] })
  end

  def test_releases_a_packages_patch_from_its_0_11_line
    @line = ZeroLine.package
    run_line("invoice/v0.11.2")

    assert_equal([["invoice/v0.11.2", false]], github.published.map { [it.tag, it.latest?] })
  end
end
