# frozen_string_literal: true

require "test_helper"
require "support/rubygems_run"

class RubyGemsListedTest < Minitest::Test
  RUN = RubyGemsRun.run do |stand_in|
    stand_in.on("GET /api/v1/versions/invoice.json", [{ "number" => "1.2.0", "platform" => "ruby" }])
    stand_in.says("POST /api/v1/gems", 409, "Repushing of gem versions is not allowed.")
  end

  def test_pushes_no_gem_that_rubygems_has_already
    assert_equal [0, nil], [RUN.status, RUN.asked("POST /api/v1/gems")]
  end
end
