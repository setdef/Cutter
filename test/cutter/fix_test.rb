# frozen_string_literal: true

require "test_helper"
require "support/carrier_fixtures"

class FixTest < Minitest::Test
  def test_is_a_fixed_fix_when_it_adds_only_fixed_entries
    assert_equal [:fixed], CarrierFixtures.under("Fixed", "Fixed").kinds
  end

  def test_is_a_security_fix_when_it_adds_only_security_entries
    assert_equal [:security], CarrierFixtures.under("Security").kinds
  end

  def test_is_of_both_kinds_when_it_adds_entries_under_both_headings
    assert_equal %i[security fixed], CarrierFixtures.under("Security", "Fixed").kinds
  end
end
