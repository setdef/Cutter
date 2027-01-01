# frozen_string_literal: true

require "test_helper"
require "support/rubygems_limit_test_case"

class RubyGemsStepWaitingTest < RubyGemsLimitTestCase
  def test_leaves_the_sign_while_the_limit_holds_files_of_a_young_release_back
    assert_equal "waiting=true\n", outputs_of_a_push(47, :limited)
  end

  def test_leaves_no_sign_once_the_release_is_2_days_old
    assert_empty outputs_of_a_push(49, :limited)
  end

  def test_leaves_no_sign_for_a_file_that_rubygems_refused
    assert_empty outputs_of_a_push(1, "No.")
  end

  private

  def outputs_of_a_push(hours_old, answer)
    files = FakeReleaseFiles.new({ "v1.2.0" => GEM }, published_at: Time.now - (hours_old * 3600))
    StepEnvironment.open do |env|
      rubygems_step(["v1.2.0"], env).run(files, catalog, FakeRegistry.new([answer]))
      File.read(env.fetch("GITHUB_OUTPUT"))
    end
  end
end
