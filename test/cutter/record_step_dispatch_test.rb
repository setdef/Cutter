# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepDispatchTest < RecordStepTestCase
  class Undispatched < FakeGitHub
    def start_workflow(workflow, _branch)
      raise Cutter::GitHub::Error,
            "GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/#{workflow}/dispatches"
    end
  end

  MESSAGE = "GitHub answered 422 to POST /repos/acme/invoice/actions/workflows/ci.yml/dispatches; v0.4.0 is " \
            "recorded on trunk in c0ffee1, and ci.yml did not start there; the next run of ci.yml on trunk tests " \
            "c0ffee1"

  def test_succeeds_and_says_the_release_is_recorded_when_ci_does_not_start
    @github = Undispatched.new(**InvoiceRepository::HELD)

    assert_equal [0, "#{MESSAGE}\n"], [record, summary]
  end

  def test_warns_when_ci_does_not_start
    @github = Undispatched.new(**InvoiceRepository::HELD)
    record

    assert_equal "::warning::#{MESSAGE}\n", out.string
  end
end
