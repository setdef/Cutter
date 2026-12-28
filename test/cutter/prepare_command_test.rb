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

  def test_gives_the_other_jobs_the_commit_and_its_version_number
    assert_equal 0, prepare
    assert_equal({ "commit" => checkout.tip, "version" => "0.4.0", "versions" => '{"":"0.4.0"}', "kept" => "true" },
                 outputs)
  end

  def test_keeps_the_commit_and_its_tag_for_the_release_job
    prepare

    assert_equal({ "commit" => checkout.tip, "tags" => ["v0.4.0"] }, ran.note)
  end

  def test_keeps_nothing_for_the_release_job_when_there_is_nothing_to_release
    held({ "CHANGELOG.md" => InvoiceChangelog::RELEASED })
    prepare

    assert_nil ran.note
  end

  def test_leaves_a_branch_alone_whose_changelog_lists_nothing_new
    held({ "CHANGELOG.md" => InvoiceChangelog::RELEASED })

    assert_equal 0, prepare
    assert_left_alone("Nothing to release")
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

  def test_gives_the_runs_commit_on_any_other_branch
    prepare("GITHUB_REF_NAME" => "bisect/4f2a9c1", "GITHUB_SHA" => RELEASED)

    assert_equal [RELEASED, 0], [outputs.fetch("commit"), checkout.fetches]
  end

  def test_gives_the_runs_commit_for_a_pull_request
    prepare("GITHUB_EVENT_NAME" => "pull_request", "GITHUB_REF_NAME" => "3/merge", "GITHUB_SHA" => RELEASED)

    assert_equal [RELEASED, ""], outputs.values_at("commit", "version")
  end

  def test_gives_the_tagged_commit_and_its_version_number_for_a_tag
    prepare("GITHUB_REF_TYPE" => "tag", "GITHUB_REF_NAME" => "v1.0.0", "GITHUB_SHA" => TIP)

    assert_equal [TIP, "1.0.0", 0], [*outputs.values_at("commit", "version"), checkout.fetches]
  end

  private

  def dated = made.files.fetch("CHANGELOG.md")
end
