# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

class ReleaseFinishedTest < ReleaseTestCase
  def setup = github_with(jobs: FAILED, **InvoiceRepository::RECORDED)

  def test_passes_though_a_job_of_the_run_failed
    assert_nil problem
  end

  def test_asks_only_for_the_release_and_trunks_changelog
    problem

    assert_equal %i[release? file], github.requests
  end
end
