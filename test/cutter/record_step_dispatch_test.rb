# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepDispatchTest < RecordStepTestCase
  # A FakeGitHub that refuses to start a workflow.
  class Undispatched < FakeGitHub
    def start_workflow(workflow, _branch)
      raise Cutter::GitHub::Error,
            "GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/#{workflow}/dispatches"
    end
  end

  def test_says_the_release_is_recorded_when_ci_does_not_start
    @github = Undispatched.new(**InvoiceRepository::HELD)

    assert_equal 1, record
    assert_equal "GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches; v0.4.0 is " \
                 "recorded on trunk in c0ffee1, and ci.yml did not start there\n", summary
  end
end
