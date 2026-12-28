# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/later_commit"

class ReleaseCommandBranchFinishTest < CommandTestCase
  def test_finishes_the_release_that_a_release_branch_published
    @github = FakeGitHub.new(**LaterCommit.patch(PatchChangelog::TAGGED))
    run_with(LaterCommit::RELEASE_BRANCH)

    assert_equal ["record-tag=v1.0.1\n", "record-commit=#{PatchRepository::TAGGED}\n"],
                 outputs.lines.grep(/\Arecord-/)
  end

  def test_leaves_the_release_of_the_commit_it_is_for_to_the_run_for_its_tag
    held = InvoiceRepository::UNRECORDED
    changelog = "#{InvoiceChangelog::TAGGED}\n## [0.3.2] - 2026-11-01\n"
    @github = FakeGitHub.new(**held, files: held.fetch(:files).merge(["CHANGELOG.md", "trunk"] => changelog))
    run_with("GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk")

    assert_match(/published=false\nrecord=false\n\z/, outputs)
  end
end
