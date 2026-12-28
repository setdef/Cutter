# frozen_string_literal: true

require "test_helper"
require "yaml"

class WorkflowRubyTest < Minitest::Test
  FOLDER = File.expand_path("../../.github/workflows", __dir__)
  JOBS = %w[build-cop proven release rubygems version].flat_map do |name|
    YAML.safe_load_file(File.join(FOLDER, "#{name}.yml")).fetch("jobs").values
  end.freeze

  def test_every_job_in_a_callers_run_installs_the_ruby_cutter_pins_right_after_checking_cutter_out
    assert_equal(["cutter/exe/install-ruby"] * JOBS.size, JOBS.map { |job| job.fetch("steps").fetch(1)["run"] })
  end

  def test_no_step_hands_the_install_a_token
    assert_empty(JOBS.map { |job| job.fetch("steps").fetch(1).fetch("env", {}) }.reduce(:merge))
  end
end
