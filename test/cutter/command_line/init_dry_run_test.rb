# frozen_string_literal: true

require "test_helper"
require "support/init_test_case"

class InitDryRunTest < InitTestCase
  def test_says_what_to_do_next_when_both_files_are_there
    add(SETTINGS => "trunk: trunk\n", ".github/workflows/build-cop.yml" => "on: push\n")

    assert_operator init("--dry-run")[1], :end_with?, NEXT
  end

  def test_writes_nothing_with_dry_run_and_shows_both_files
    _, out, _, written = init("-n")

    assert_equal [nil, nil], [written, cop]
    assert_includes out, "Would write .config/cutter.yml:\n\n  # yaml-language-server"
    assert_includes out, "Next, run cutter init without --dry-run to write them.\n"
  end
end
