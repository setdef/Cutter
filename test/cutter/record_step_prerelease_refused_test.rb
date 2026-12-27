# frozen_string_literal: true

require "test_helper"
require "support/beside_record_test_case"

class RecordStepPrereleaseRefusedTest < BesideRecordTestCase
  # The version of v2.0.0-beta.1 didn't reach trunk.
  VARIABLES = { **BesideRecordTestCase::VARIABLES, "GITHUB_REF_NAME" => "v2.0.0-beta.1",
                                                   "CUTTER_ISSUES" => "true" }.freeze
  NEXT = "; the next release writes its version there"

  def initialize(name)
    super
    @settings = "breaking: pre-release\n#{@settings}"
  end

  def test_leaves_the_version_to_the_next_release_when_every_push_loses_its_race
    refuse(FakeCheckout::LOST, 3)

    assert_equal "trunk moved under every try to write v2.0.0-beta.1 into the version files#{NEXT}\n", summary
    assert_empty tracker.changes
  end

  def test_leaves_the_version_to_the_next_release_when_git_cant_push
    refuse("", 1)

    assert_equal "git push failed#{NEXT}\n", summary
  end

  def test_files_an_issue_when_github_refuses_the_push
    refuse("!\tHEAD:refs/heads/trunk\t[remote rejected] (protected branch hook declined)\n", 1)

    assert_equal ["Cutter can't finish the release of `v2.0.0-beta.1`"], tracker.changes.map(&:title)
  end

  private

  def refuse(answer, times)
    record_on(FakeCheckout.new(FILES, answers: [answer] * times))
  end
end
