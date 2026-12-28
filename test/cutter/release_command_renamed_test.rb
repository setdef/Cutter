# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandRenamedTest < UntaggedTestCase
  FILE = "trunk: main\n"
  # acme/invoice, whose mainline branch is `main`, beside a branch called
  # `trunk` that is for something else.
  MAIN = HELD.merge(trunk: ["d" * 40], branches: { "main" => HELD.fetch(:trunk) },
                    files: HELD.fetch(:files).merge([".config/cutter.yml", SHA] => FILE)).freeze
  RUN = { "GITHUB_REF_NAME" => "main" }.freeze

  def initialize(name)
    super
    @github = FakeGitHub.new(**MAIN, jobs: PASSED)
  end

  def test_releases_a_commit_of_the_named_branch
    status = run_untagged(RUN)

    assert_equal [0, [FakeTags::Created.new("v0.4.0", SHA, :run)]], [status, github.created]
    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_keeps_the_inputs_for_the_settings_the_file_lacks
    run_untagged(RUN)

    assert_equal(["Invoice 0.4.0"], github.published.map { it.page.title })
  end

  def test_previews_nothing_for_the_other_branch_called_trunk
    run_untagged

    assert_equal [[], "Cutter previews nothing for the branch trunk, since it previews only main or a release/X.Y " \
                      "branch.\n"], [github.created, summary]
  end

  def test_records_a_release_that_the_named_branchs_changelog_lacks
    files = MAIN.fetch(:files).merge(["CHANGELOG.md", "main"] => InvoiceChangelog::TAGGED)
    @github = FakeGitHub.new(**MAIN, files:, tags: { "v0.4.0" => SHA }, releases: ["v0.4.0"], jobs: PASSED)
    run_untagged(RUN)

    assert_includes summary, "main's changelog has no ## [0.4.0] heading yet, so Cutter records the release"
  end
end
