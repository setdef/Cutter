# frozen_string_literal: true

require "test_helper"
require "yaml"

class RubyGemsWorkflowSetupTest < Minitest::Test
  STEPS = YAML.safe_load_file(File.expand_path("../../.github/workflows/rubygems.yml", __dir__))
              .dig("jobs", "rubygems", "steps").to_h { [it["name"], it] }.freeze
  DOWNLOADS = ["Check out Cutter at the commit the caller pinned", "Install Ruby"].freeze

  def test_fails_no_run_for_a_branch_for_a_download_of_cutter_or_its_ruby
    assert_equal(["${{ github.ref_type == 'branch' }}"] * 2,
                 STEPS.values_at(*DOWNLOADS).map { it["continue-on-error"] })
  end

  def test_pushes_only_once_both_are_there
    assert_equal(["steps.cutter.outcome == 'success'", "steps.ruby.outcome == 'success'"],
                 STEPS.values_at("Install Ruby", "Publish to RubyGems.org").map { it["if"] })
  end

  def test_says_what_to_run_again_when_either_is_missing
    assert_equal "steps.ruby.outcome != 'success'", STEPS.dig("Leave the gems to a person", "if")
    assert_includes STEPS.dig("Leave the gems to a person", "run"), "run the rubygems job of this run again"
  end
end
