# frozen_string_literal: true

require "test_helper"
require "support/late_entries_test_case"

class LateEntriesLinesTest < LateEntriesTestCase
  # A section that the newest release's commit didn't have, of a release
  # before it whose record landed after the newest release's commit.
  LATER = { "0.4.1" => [SENDS], "0.4.0" => [FIXES], **RELEASED }.freeze

  def initialize(name)
    super
    code([FIXES, SENDS], RELEASED)
    trunk.tag("v0.4.1")
    trunk.commit("lib/invoice/version.rb", [], LATER)
  end

  def test_takes_both_records_for_what_the_releases_listed
    assert_equal [[], []], told_apart
  end

  def test_compares_each_section_with_what_its_own_release_listed
    code([], { **LATER, "0.4.0" => [FIXES, "Export."] })

    assert_equal [["Export."], []], told_apart
  end
end
