# frozen_string_literal: true

require "test_helper"
require "support/run_settings_test_case"

class RunSettingsTagTest < RunSettingsTestCase
  TAG = { "GITHUB_REF_TYPE" => "tag" }.freeze

  def test_takes_the_names_of_a_patchs_tag_on_a_line_from_the_default_branch
    assert_equal %w[main production], names(read("v1.0.1", TAG))
    assert_equal %w[main production], names(read("invoice/1.0.1", TAG))
    assert_equal %w[main production], names(read("v0.11.2", TAG))
  end

  def test_takes_the_names_of_a_patchs_tag_on_the_mainline_branch_from_its_own_file
    github.branch = "develop"
    hold(SHA => "trunk: develop\n")

    assert_equal %w[develop stable], names(read("v1.4.1", TAG))
  end

  def test_takes_the_names_of_any_other_tag_from_its_own_file
    %w[v1.1.0 v0.4.0 v2.0.0-beta.1].each { assert_equal %w[trunk stable], names(read(it, TAG)), it }
  end
end
