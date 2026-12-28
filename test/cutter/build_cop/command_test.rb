# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandTest < BuildCopCommandTestCase
  def test_writes_each_branchs_step_under_what_it_did_with_them
    command

    assert_equal "The build cop took each step below.\n\n" \
                 "- **trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and #{BROKE.short} is the only commit " \
                 "it tested since the last passing run, #{BESIDE}, so the build cop reverts it, pushes the revert to " \
                 "trunk, and starts CI there.\n", summary
  end
end
