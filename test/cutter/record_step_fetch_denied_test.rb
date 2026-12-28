# frozen_string_literal: true

require "test_helper"
require "support/issue_changes"
require "support/record_step_test_case"

class RecordStepFetchDeniedTest < RecordStepTestCase
  include IssueChanges

  VARIABLES = RecordStepTestCase::VARIABLES.merge("CUTTER_ISSUES" => "true").freeze
  URL = "https://github.com/acme/invoice.git/"
  FORBIDDEN = "fatal: unable to access '#{URL}': The requested URL returned error: 403\n".freeze
  BAD_GATEWAY = "fatal: unable to access '#{URL}': The requested URL returned error: 502\n".freeze

  class Unfetchable < FakeCheckout
    def initialize(files, err)
      super(files)
      @err = err
    end

    def fetch = raise(Cutter::GitFailure.new("git fetch failed", stderr: @err))
  end

  def test_files_the_releases_issue_when_github_refuses_the_fetch_for_want_of_access
    status = fetching(FORBIDDEN)

    assert_equal [0, ["Cutter can't finish the release of `v0.4.0`"]], [status, filed_titles]
  end

  def test_says_what_github_answered_and_no_later_run_helps
    fetching(FORBIDDEN)

    assert_equal "GitHub answered 403 to the fetch of trunk\n", summary.lines.first
  end

  def test_files_nothing_when_the_fetch_failed_for_another_cause
    status = fetching(BAD_GATEWAY)

    assert_equal [0, [], "git fetch failed; a later run of the release job records it\n"],
                 [status, filed_titles, summary]
  end

  private

  def fetching(err)
    @checkout = Unfetchable.new(TRUNK, err)
    record
  end
end
