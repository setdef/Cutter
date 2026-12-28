# frozen_string_literal: true

require "test_helper"
require "support/scarce_test_case"

class ReleaseCommandUntaggedLimitMetTest < ScarceTestCase
  module OthersAsk
    def jobs = super.tap { allowance.keep(1000) }
  end

  def test_looks_again_right_before_the_tag
    # Another workflow takes what is left while the run looks at its jobs.
    allow(1000)
    github.extend(OthersAsk)
    run_packages

    assert_empty github.created
  end
end
