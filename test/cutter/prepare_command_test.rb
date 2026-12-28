# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandTest < PrepareTestCase
  def test_pushes_one_commit_with_the_version_number_and_the_dated_heading
    prepare

    # The date is the one in UTC.
    heading = InvoiceChangelog::RECORDED.sub("2026-11-28", "2026-11-27").lines.first(5)

    assert_equal ["VERSION = \"0.4.0\"\n", heading],
                 [made.files.fetch("lib/version.rb"), dated.lines.first(5)]
    assert_equal 1, pushed.size
  end

  def test_names_the_release_in_the_commits_subject_and_the_run_in_its_body
    prepare

    assert_equal "chore: release v0.4.0\n\nhttps://github.com/acme/invoice/actions/runs/7 made this commit.\n",
                 made.message
  end

  def test_works_out_the_release_from_the_branchs_newest_commit
    # Someone pushed after the run started.
    prepare("GITHUB_SHA" => RELEASED)

    assert_equal "0.4.0", outputs.fetch("version")
  end

  def test_starts_again_from_the_newest_commit_when_someone_else_pushes_first
    scene.checkout = FakeCheckout.new(FILES, answers: [FakeCheckout::LOST])
    prepare

    assert_equal [2, true], [checkout.fetches, made.files.key?("rival.txt")]
  end

  private

  def dated = made.files.fetch("CHANGELOG.md")
end
