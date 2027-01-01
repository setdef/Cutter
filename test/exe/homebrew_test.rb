# frozen_string_literal: true

require "test_helper"
require "support/artifact_folder"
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

  def test_says_what_it_would_publish_in_a_run_that_released_nothing
    ran = HomebrewRun.run({ "CUTTER_RELEASES" => "{}", "CUTTER_ARTIFACT" => "release" })

    assert_equal [0, "The artifact holds no file that a program is installed from.\n"], ran.ended
    assert_equal InvoiceFormula::TEXT, ran.formula
  end

  def test_says_that_it_couldnt_download_what_it_would_publish
    ran = ArtifactFolder.open("invoice-arm64-darwin.tar.gz" => "half") do |folder|
      HomebrewRun.run({ "CUTTER_RELEASES" => "{}", "CUTTER_ARTIFACT" => "release", "CUTTER_ARTIFACT_PATH" => folder,
                        "CUTTER_ARTIFACT_DOWNLOAD" => "failure" })
    end

    assert_equal 0, ran.status
    assert_includes ran.summary, "Cutter can't tell what it would publish to Homebrew, in acme/homebrew-tap: " \
                                 "the artifact release could not be downloaded from this run"
  end
end
