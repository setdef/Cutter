# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierRunTokenTest < CarrierTestCase
  def test_carries_without_an_app_where_github_takes_the_push_whatever_the_workflow_files
    hold(differing: true)

    assert_equal "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n", said.last
    assert_equal [:run], clones.clone.pushes
  end

  def test_never_pushes_with_the_apps_token_past_a_refusal_where_the_workflow_files_are_the_default_branchs
    hold(apps: [:app])
    clone_with(fixes: [ROUNDS], push: :refused)

    assert_equal ["`release/1.0` can't take carried fixes, and they wait for you"], outcome.concerns.map(&:title)
    assert_equal [:run], clones.clone.pushes
  end
end
