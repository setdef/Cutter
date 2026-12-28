# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandHistoryTest < PrepareTestCase
  OTHER = "3e1d2c4".ljust(40, "0").freeze
  CODE = { TIP => ["lib/invoice.rb"], OTHER => ["lib/invoice.rb"] }.freeze
  FIXED = "## [Unreleased]\n\n### Fixed\n\n- A crash on an empty invoice.\n"

  def test_counts_no_tag_of_another_branch_as_the_release_before
    held({ "CHANGELOG.md" => FIXED }, branches: { "release/0.4" => [RELEASED, OTHER] }, changed: CODE,
                                      tags: { "v0.3.2" => RELEASED, "v0.4.1" => OTHER })
    prepare

    assert_equal "0.3.3", outputs.fetch("version")
  end

  def test_counts_on_from_a_tag_that_cutter_2_put_beside_the_branch
    # Its commit's parent is the branch's newest commit.
    held({ "CHANGELOG.md" => FIXED }, tags: { "v0.3.2" => RELEASED, "v0.4.0" => OTHER }, beside: { OTHER => TIP },
                                      releases: ["v0.3.2"], changed: CODE)
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
  end

  def test_counts_on_from_a_tag_of_a_release_branch_whose_release_is_gone
    earlier = "## [1.0.1] - 2026-11-20\n\n### Fixed\n\n- A crash.\n"
    line = { trunk: [RELEASED], branches: { "release/1.0" => [RELEASED, OTHER, TIP] }, changed: CODE,
             tags: { "v1.0.0" => RELEASED, "v1.0.1" => OTHER }, releases: ["v1.0.0"] }
    held({ "CHANGELOG.md" => "#{FIXED}\n#{earlier}", "lib/version.rb" => nil }, **line)
    prepare("GITHUB_REF_NAME" => "release/1.0")

    assert_equal "1.0.2", outputs.fetch("version")
  end
end
