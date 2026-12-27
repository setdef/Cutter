# frozen_string_literal: true

require "test_helper"
require "support/scoop_run"

class ScoopScriptTest < Minitest::Test
  def test_puts_the_release_in_the_owners_bucket
    ran = ScoopRun.run

    assert_equal [0, "Published invoice 1.3.0 to Scoop, in acme/scoop-bucket.\n"], ran.ended
    assert_includes ran.formula, "/v1.3.0/invoice-x64-mingw-ucrt.zip\",\n"
  end

  def test_has_scoops_validator_check_the_manifest_before_it_is_pushed
    assert_match %r{check\.ps1 scoop-folder \S+/bucket/invoice\.json$}, ScoopRun.run.brewed
  end

  def test_gives_pwsh_no_variable_of_the_jobs
    refute_match(/GITHUB|CUTTER_|TOKEN|private-half/, ScoopRun.run.brewed.gsub(/^\S*-NoProfile.*$/, ""))
  end

  def test_never_writes_the_token_or_the_key
    refute_match(/run-token|private-half/, ScoopRun.run.output)
  end

  def test_files_an_issue_for_a_bucket_that_github_doesnt_show
    run = ScoopRun.run({ "CUTTER_BUCKET" => "acme/scoop-tools" })

    assert_includes run.out, "GitHub shows this job no repository acme/scoop-tools"
  end
end
