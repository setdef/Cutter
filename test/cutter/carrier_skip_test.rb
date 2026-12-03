# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierSkipTest < CarrierTestCase
  def test_says_which_fixes_it_skipped_and_why
    clone_with(fixes: [ROUNDS, DUE], problems: { ROUNDS.sha => "its cherry-pick conflicts in lib/total.rb" })

    assert_equal "Cutter skipped on release/1.0 1111111, since its cherry-pick conflicts in lib/total.rb. Carried " \
                 "2222222 onto release/1.0 in ccccccc, and started ci.yml there.\n", said.last
  end

  def test_pushes_nothing_when_it_skipped_every_fix
    clone_with(fixes: [ROUNDS], problems: { ROUNDS.sha => "release/1.0 has its change already" })

    assert_equal "::notice::Cutter skipped on release/1.0 1111111, since release/1.0 has its change already.\n",
                 said.first
    assert_empty clones.clone.pushes
  end
end
