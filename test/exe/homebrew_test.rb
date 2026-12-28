# frozen_string_literal: true

require "test_helper"
require "support/homebrew_run"

class HomebrewScriptTest < Minitest::Test
  def test_puts_the_release_in_the_owners_tap
    assert_includes HomebrewRun.run.formula,
                    "/v1.3.0/invoice-arm64-darwin.tar.gz\"\n  sha256 \"#{'e' * 64}\"\n"
  end

  def test_says_what_it_published
    assert_equal [0, "Published invoice 1.3.0 to Homebrew, in acme/homebrew-tap.\n"], HomebrewRun.run.ended
  end

  def test_has_homebrew_check_the_formula_before_it_is_pushed
    assert_equal ["trust acme/tap", "audit --formula --os=all --arch=all acme/tap/invoice"],
                 HomebrewRun.run.brewed.lines(chomp: true).grep(/\A(?:trust|audit)/)
  end

  def test_gives_homebrew_no_variable_of_the_jobs
    refute_match(/GITHUB|CUTTER|TOKEN|PRIVATE KEY/, HomebrewRun.run.brewed)
  end

  def test_pushes_nothing_that_homebrew_didnt_check
    ran = HomebrewRun.run({ "CUTTER_CHECKED" => "" })

    assert_includes ran.out, "the check of Formula/invoice.rb didn't run on what is there now"
    assert_equal InvoiceFormula::TEXT, ran.formula
  end

  def test_never_writes_the_token_or_the_key
    refute_match(/run-token|PRIVATE KEY/, HomebrewRun.run.output)
  end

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

  def test_says_what_it_would_publish_in_a_run_that_released_nothing
    ran = HomebrewRun.run({ "CUTTER_RELEASES" => "{}", "CUTTER_ARTIFACT" => "release" })

    assert_equal [0, "The artifact holds no file that a program is installed from.\n"], ran.ended
    assert_equal InvoiceFormula::TEXT, ran.formula
  end

  def test_warns_of_a_releases_input_that_it_cant_read
    ran = HomebrewRun.run({ "CUTTER_RELEASES" => "[]" })

    assert_equal [0, ""], ran.ended
    assert_match(/\A::warning::the releases input is no object/, ran.out)
  end
end
