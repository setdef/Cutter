# frozen_string_literal: true

require "test_helper"
require "support/run_settings_test_case"

class RunSettingsTestedTest < RunSettingsTestCase
  ONLY = "tag-tested-commits-only: true\n"

  def test_tags_only_tested_commits_of_a_line_once_the_default_branch_says_so
    hold("production" => "#{NAMED}#{ONLY}")

    assert_predicate read("release/1.0"), :tag_tested_commits_only?
  end

  def test_tags_only_tested_commits_of_a_line_that_says_so_itself
    hold(SHA => ONLY)

    assert_predicate read("release/1.0"), :tag_tested_commits_only?
  end

  def test_takes_a_leave_to_tag_untested_commits_from_the_lines_own_file_alone
    hold("production" => "#{NAMED}tag-tested-commits-only: false\n")

    refute_predicate read("release/1.0"), :tag_untested_commits?
  end

  def test_goes_by_its_own_file_on_any_other_branch
    hold("production" => "#{NAMED}#{ONLY}")

    refute_predicate read("trunk"), :tag_tested_commits_only?
  end
end
