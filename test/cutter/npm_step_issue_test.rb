# frozen_string_literal: true

require "test_helper"
require "support/npm_test_case"

class NpmStepIssueTest < NpmTestCase
  def test_files_one_issue_for_the_release_and_succeeds
    npm_with(trusted: [])

    assert_equal [0, ["Cutter can't publish `v0.4.0` to npm"]], [publish.first, desk.concerns.map(&:title)]
  end

  def test_gives_the_command_that_sets_every_package_up
    npm_with(trusted: [])
    publish

    assert_includes body, "cutter connect npm #{LINUX} #{MAC} #{MAIN}\n"
    assert_includes body, "2. Run the `npm` job of the run named below again."
  end

  def test_says_once_to_put_two_problems_right
    npm_with(refusals: { LINUX => "npm publish failed: 403" })
    publish

    assert_equal [1, 0], [body.scan("Put right what the lines").size, body.scan("cutter connect").size]
  end

  def test_says_which_input_to_give_when_it_cant_read_the_releases
    concern = Cutter::UnpublishedPackages::UNREAD.concern("the releases input is no object")

    assert_includes concern.body("[Run 7](https://example.com)"), "`${{ needs.release.outputs.releases }}`"
  end

  private

  def body = desk.concerns.fetch(0).body("[Run 7](https://example.com)")
end
