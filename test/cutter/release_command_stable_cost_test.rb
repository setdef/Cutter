# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandStableCostTest < ReleaseCommandTestCase
  MADE = "chore: release v1.0.0\n\nhttps://github.com/acme/invoice/actions/runs/6 made this commit.\n"

  def test_asks_for_the_tags_once_where_the_run_has_listed_them
    held(tags: { "v0.3.2" => RELEASED, "v1.0.0" => PREPARED }, releases: ["v1.0.0"],
         messages: { PREPARED => MADE })
    release({}, note: nil)

    assert_equal [1, ["stable"]], [github.requests.count(:tags), github.moved.map(&:branch)]
  end

  def test_asks_nothing_of_a_release_or_of_stable_below_one
    release({}, note: nil)

    asked = github.requests

    assert_equal [1, false], [asked.count(:branch_commit), asked.include?(:release?)]
  end

  def test_asks_nothing_of_stable_in_a_repository_of_several_packages
    packages = "packages:\n  - prefix: invoice/\n    changelog: CHANGELOG.md\n"
    held(files: { [".config/cutter.yml", RELEASED] => packages }, tags: { "v1.0.0" => PREPARED },
         releases: ["v1.0.0"])
    release({}, note: nil)

    asked = github.requests

    assert_equal [1, [], []], [asked.count(:branch_commit), asked & %i[tags release?], github.moved]
  end
end
