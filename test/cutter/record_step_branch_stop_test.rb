# frozen_string_literal: true

require "test_helper"
require "support/patch_record_test_case"

class RecordStepBranchStopTest < PatchRecordTestCase
  def test_touches_no_trunk_when_the_release_branch_has_no_changelog
    on_branch({ "README.md" => "# Invoice\n" })

    assert_equal [0, "CHANGELOG.md at c0ffee0 on #{BRANCH} is not a file\n", 0], [record, summary, trunk.fetches]
  end

  def test_names_the_release_branch_that_moved_under_every_try
    on_branch({ "CHANGELOG.md" => PatchChangelog::TAGGED }, answers: [FakeCheckout::LOST] * 3)
    record

    assert_equal "#{BRANCH} moved under every try to record v1.0.1; a later run of the release job records " \
                 "it\n", summary
  end

  def test_records_on_trunk_what_the_release_branch_records_already
    on_branch({ "CHANGELOG.md" => "## [Unreleased]\n\n## [1.0.1] - 2026-11-27\n" })

    assert_equal [0, [], 1], [record, pushed, trunk.pushed.size]
    assert_equal "The changelog on #{BRANCH} already records v1.0.1, so Cutter made no commit and started no " \
                 "workflow there.\nRecorded v1.0.1 on trunk in #{trunk.tip}, and started ci.yml there.\n" \
                 "Created stable at 4f2a9c1, the commit of v1.0.1.\n", summary
  end

  def test_stops_a_record_of_a_commit_on_no_branch_it_releases_from
    @github = FakeGitHub.new(**PatchRepository::HELD, branches: {})

    assert_equal [0, "v1.0.1 points at 4f2a9c1, which is on no branch Cutter releases from\n", 0],
                 [record, summary, checkout.fetches]
  end
end
