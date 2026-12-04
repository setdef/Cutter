# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierTest < CarrierTestCase
  def test_carries_each_fix_the_line_lacks_and_starts_ci_there
    clone_with(fixes: [ROUNDS, DUE])

    assert_equal ["", "Carried 1111111 and 2222222 onto release/1.0 in ccccccc, and started ci.yml there.\n"], said
    assert_equal [FakeLines::Started.new("ci.yml", "release/1.0")], github.requests
  end

  def test_leaves_out_a_fix_that_a_cherry_picked_commit_on_the_line_names
    hold(commits: { "release/1.0" => [PICK] })
    clone_with(fixes: [ROUNDS, DUE])

    said

    assert_equal [DUE.sha], clones.clone.carried
  end

  def test_carries_nothing_onto_a_line_that_holds_every_commit_of_the_release
    hold(lacking: false)

    assert_equal ["", "release/1.0 lacks no fix of the kinds it takes, released from trunk up to v1.1.0.\n"], said
    assert_empty clones.clone.pushes
  end

  def test_carries_only_the_fixes_of_the_kinds_the_line_lives_for
    escapes = CarrierFixtures.fix("3", "Escapes the name.", "Security")
    clone_with(fixes: [ROUNDS, escapes])
    line = Cutter::ReleaseLine.new("release/1.0", TIP, Cutter::Version::STABLE, [:security])

    Cutter::Carrier.new(github, clones, "ci.yml", "CHANGELOG.md").onto(line, RELEASED, :passed)

    assert_equal [escapes.sha], clones.clone.carried
  end
end
