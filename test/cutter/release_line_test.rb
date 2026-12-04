# frozen_string_literal: true

require "test_helper"
require "cutter/release_line"
require "support/carrier_fixtures"

class ReleaseLineTest < Minitest::Test
  SHA = "a" * 40
  # A fix of each kind, and one of both.
  FIXES = [CarrierFixtures.under("Fixed"), CarrierFixtures.under("Security"),
           CarrierFixtures.under("Fixed", "Security")].freeze

  def test_takes_a_fix_of_each_kind_it_lives_for
    line = Cutter::ReleaseLine.new("release/1.0", SHA, Cutter::Version::STABLE, Cutter::Fix::KINDS.values)

    assert_equal FIXES, line.taken(FIXES)
  end

  def test_takes_only_a_fix_of_a_kind_it_lives_for
    line = Cutter::ReleaseLine.new("release/1.0", SHA, Cutter::Version::STABLE, [:security])

    assert_equal FIXES.drop(1), line.taken(FIXES)
  end
end
