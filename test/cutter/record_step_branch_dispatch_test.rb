# frozen_string_literal: true

require "test_helper"
require "support/patch_record_test_case"

class RecordStepBranchDispatchTest < PatchRecordTestCase
  class Undispatched < FakeGitHub
    def start_workflow(workflow, branch)
      super
      raise Cutter::GitHub::Error,
            "GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/#{workflow}/dispatches"
    end
  end

  def test_records_on_trunk_when_ci_does_not_start_on_the_release_branch
    @github = Undispatched.new(**PatchRepository::HELD)

    assert_equal [0, 1, ["release/1.0", "trunk"]], [record, trunk.pushed.size, started.map(&:branch)]
    assert summary.start_with?("GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches; " \
                               "v1.0.1 is recorded on #{BRANCH} in c0ffee1, and ci.yml did not start there; " \
                               "the next run of ci.yml on #{BRANCH} tests c0ffee1\n")
  end
end
