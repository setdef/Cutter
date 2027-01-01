# frozen_string_literal: true

require "test_helper"
require "cutter/releases_output"
require "support/rubygems_run"

class RubyGemsExeTest < Minitest::Test
  RUN = RubyGemsRun.run

  def test_pushes_the_gem_of_the_release_to_rubygems_and_succeeds
    assert_equal [0, "gem bytes", "rubygems_key"],
                 [RUN.status, *RUN.asked("POST /api/v1/gems").then { [it.body, it.headers["authorization"]] }]
  end

  def test_asks_rubygems_for_a_gems_versions_before_it_downloads_the_gem
    assert_operator RUN.position("GET /api/v1/versions/invoice.json"), :<,
                    RUN.position("GET #{RubyGemsRun::ASSET}")
  end

  def test_asks_github_with_the_runs_token_from_standard_input
    assert_equal "Bearer run-token",
                 RUN.asked("GET /repos/acme/invoice/releases/tags/v1.2.0").headers["authorization"]
  end

  def test_asks_for_the_id_token_with_the_token_from_standard_input
    assert_equal "Bearer request-token",
                 RUN.asked("GET /idtoken?api-version=2.0&audience=rubygems.org").headers["authorization"]
  end

  def test_says_what_it_pushed
    assert_equal "Published invoice-1.2.0.gem to RubyGems.org.\n", RUN.summary
  end

  def test_never_writes_a_token_or_the_key_but_to_mask_it
    written = RUN.output.lines.reject { it.start_with?("::add-mask::") }.join

    assert_empty(RubyGemsRun::SECRETS.select { written.include?(it) })
  end

  def test_masks_the_id_token_and_the_key
    assert_equal ["::add-mask::id.token\n", "::add-mask::rubygems_key\n"], RUN.out.lines.grep(/add-mask/)
  end

  def test_warns_of_a_releases_input_it_cant_read
    assert_equal [0, "::warning::#{Cutter::ReleasesOutput::UNREAD}\n"],
                 RubyGemsRun.run("[]").to_h.values_at(:status, :out)
  end
end
