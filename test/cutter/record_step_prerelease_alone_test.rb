# frozen_string_literal: true

require "test_helper"
require "support/beside_record_test_case"
require "support/unfetched_checkout"

class RecordStepPrereleaseAloneTest < BesideRecordTestCase
  VARIABLES = { **BesideRecordTestCase::VARIABLES, "GITHUB_REF_NAME" => "v2.0.0-beta.1" }.freeze
  # Trunk once the version commit of v2.0.0-beta.1 is over its tip.
  STATED = { GEM => %(VERSION = "2.0.0.pre.beta.1"\n) }.freeze

  class OnTheTip < FakeCheckout
    def continue_from(commit)
      # The checkout is of the commit that the released one is on.
      super
      commit
    end
  end

  def initialize(name)
    super
    @settings = "breaking: pre-release\n#{@settings}"
  end

  def test_pushes_the_released_commit_with_none_of_its_own
    record_on(OnTheTip.new(STATED))

    assert_equal([[:fetch, STATED]], pushed.map { [it.message, it.files] })
  end

  def test_leaves_the_version_to_the_next_release_when_git_cant_fetch
    record_on(UnfetchedCheckout.new(""))

    assert_equal "git fetch failed; the next release writes its version there\n", summary
  end
end
