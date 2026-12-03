# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierPushTest < CarrierTestCase
  APP = :app_token

  def test_pushes_with_the_apps_token_and_starts_nothing_where_the_workflow_files_differ
    hold(differing: true, apps: [APP])

    assert_equal "Carried 1111111 onto release/1.0 in ccccccc.\n", said.last
    assert_equal [[APP], []], [clones.clone.pushes, github.requests]
  end

  def test_pushes_with_the_apps_token_where_a_carried_fix_changes_a_workflow_file
    hold(differing: false, apps: [APP])
    clone_with(fixes: [ROUNDS], changing: TIP)

    assert_equal "Carried 1111111 onto release/1.0 in ccccccc.\n", said.last
    assert_equal [[APP], []], [clones.clone.pushes, github.requests]
  end

  def test_pushes_nothing_without_an_app_where_the_workflow_files_differ
    hold(differing: true)

    assert_match(/give the release workflow a GitHub App/, said.first)
    assert_empty clones.clone.pushes
  end

  def test_warns_when_another_push_came_first
    clone_with(fixes: [ROUNDS], push: :raced)

    assert_equal "::warning::release/1.0 moved while Cutter carried fixes onto it; a later run carries them\n",
                 said.first
    assert_empty github.requests
  end
end
