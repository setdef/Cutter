# frozen_string_literal: true

require "test_helper"
require "support/backports_test_case"

class BackportsZeroTest < BackportsTestCase
  # Two minor versions below 0.12, and three from 1.0.0 on.
  VERSIONS = %w[0.10.0 0.11.0 0.11.1 0.12.0 1.0.0 1.1.0 2.0.0].freeze
  ALSO = { "before-1.0" => true }.freeze

  def initialize(name)
    super
    @tags = VERSIONS.to_h { ["v#{it}", it.delete(".").ljust(40, "0")] }
    @released = "0.12.0"
  end

  def test_takes_no_fix_below_1_0_0_unless_the_project_asks
    assert_empty living({})
    assert_empty living({ "fixed" => [{ "newest-minors" => 3 }], "before-1.0" => false })
  end

  def test_takes_fixes_there_by_the_same_rules_once_it_does
    assert_equal [["release/0.11", %i[fixed security]]], living(ALSO)
    assert_equal %w[release/0.11 release/0.10],
                 living({ **ALSO, "fixed" => [{ "newest-minors" => 2 }] }).map(&:first)
  end

  def test_takes_fixes_onto_the_versions_from_1_0_0_on_either_way
    @released = "2.0.0"

    assert_equal [["release/1.1", %i[fixed security]]], living({})
  end

  def test_takes_nothing_onto_a_version_past_its_last_day
    assert_empty living({ **ALSO, "end-of-life" => { "release/0.11" => "2026-12-03" } })
  end
end
