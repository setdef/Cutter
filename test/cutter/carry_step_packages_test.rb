# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"
require "support/two_package_lines"

class CarryStepPackagesTest < CarryStepTestCase
  def test_carries_each_package_that_a_run_released_onto_its_own_lines
    hold(**TwoPackageLines.held(POLICY, V103, V110))
    released = ReleasesOutput.of("invoice/v1.1.0", "receipt/v1.1.0", commit: V110)

    assert_equal [0, "Carried 1111111 onto invoice/release/1.0 in ccccccc, and started ci.yml there.\n" \
                     "Carried 1111111 onto receipt/release/1.0 in ccccccc, and started ci.yml there.\n"],
                 carry("CUTTER_PUBLISHED" => "true", "CUTTER_RELEASES" => released)
  end
end
