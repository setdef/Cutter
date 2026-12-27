# frozen_string_literal: true

require "test_helper"
require "support/proven_test_case"

class ProvenTestedTest < ProvenTestCase
  ONLY = "tag-tested-commits-only: true\n"
  REASON = "tag-tested-commits-only is true, so a commit that may get a tag has to be tested whole"
  LINE = { "GITHUB_REF" => "refs/heads/release/0.4", "GITHUB_REF_NAME" => "release/0.4", "GITHUB_REF_TYPE" => "branch",
           "CUTTER_DEFAULT_BRANCH" => "production" }.freeze

  def test_doubts_a_version_commit_where_only_tested_commits_get_a_tag
    written("0.3.2", "0.4.0", settings: "#{ONLY}#{declared}")

    assert_doubted(REASON)
  end

  def test_doubts_a_record_commit_there_since_a_later_release_may_tag_it
    hold(Cutter::CutterCommit.record("v0.4.0").to_s, { SHA => { settings_file => "#{ONLY}title: Invoice\n" } })

    assert_doubted(REASON)
  end

  def test_doubts_a_version_commit_on_a_line_once_the_default_branch_says_so
    written("0.3.2", "0.4.0")
    github.define_singleton_method(:file) { |path, at| at == "production" ? ONLY : super(path, at) }

    assert_includes ran(LINE).fetch(1), REASON
  end
end
