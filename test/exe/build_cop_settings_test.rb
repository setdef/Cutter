# frozen_string_literal: true

require "test_helper"
require "support/build_cop_child"
require "support/build_cop_kind"
require "support/canned_build_cop"
require "support/github_stand_in"

class BuildCopSettingsExecutableTest < Minitest::Test
  FILE = "GET #{CannedBuildCop::REPO}/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}".freeze
  KIND = BuildCopKind.plain(BuildCopKind::TOKEN)

  def self.given(settings)
    # Each run asks only the stand-in, which answers the settings file and the
    # runs of trunk; the trunk's repository is never reached.
    GitHubStandIn.open do |stand_in|
      stand_in.raw(FILE, settings)
      CannedBuildCop.new(stand_in, broke: "b" * 40, passed: "a" * 40).answer
      status, out, _err, outputs, summary = BuildCopChild.run(stand_in.url, "http://127.0.0.1:1", KIND)
      [status, out, outputs, summary, stand_in.requests.map(&:line)]
    end
  end

  # One run serves the tests of each kind, since it gives the same result each time.
  UNUSABLE = given("changelog: 1\n")

  def test_stops_for_a_file_it_cant_use_and_asks_for_nothing_but_the_file
    assert_equal [1, ["GET /repos/acme/invoice/contents/.config/cutter.yml?ref=#{StepEnvironment::SHA}"]],
                 [UNUSABLE[0], UNUSABLE.last]
  end

  def test_says_which_key_of_the_file_is_wrong
    assert_equal "::error::Cutter can't use .config/cutter.yml at 4f2a9c1: changelog is not a string\n", UNUSABLE[1]
  end
end
