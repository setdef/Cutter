# frozen_string_literal: true

require "test_helper"
require "support/homebrew_run"

class HomebrewStoppedTest < Minitest::Test
  def test_files_an_issue_for_a_job_with_no_key
    run = HomebrewRun.run({ "CUTTER_ISSUES" => "true" }, input: "run-token\n") do |stand_in|
      stand_in.on("GET /repos/acme/invoice/issues?creator=app&labels=cutter&state=open&per_page=100", [])
    end

    assert_includes run.out,
                    "Cutter can't publish v1.3.0 to Homebrew: the app-id input is set, but the homebrew " \
                    "job got no app-private-key secret"
    assert_equal InvoiceFormula::TEXT, run.formula
  end

  def test_files_an_issue_for_a_tap_that_github_doesnt_show
    run = HomebrewRun.run({ "CUTTER_TAP" => "acme/homebrew-tools" })

    assert_includes run.out, "GitHub shows this job no repository acme/homebrew-tools"
  end

  def test_warns_of_a_releases_input_that_it_cant_read
    ran = HomebrewRun.run({ "CUTTER_RELEASES" => "[]" })

    assert_equal [0, ""], ran.ended
    assert_match(/\A::warning::the releases input is no object/, ran.out)
  end
end
