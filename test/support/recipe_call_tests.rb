# frozen_string_literal: true

require "support/recipe_workflow"

module RecipeCallTests
  include RecipeWorkflow

  HANDOVER = "exec env -u CUTTER_GITHUB_TOKEN -u CUTTER_APP_PRIVATE_KEY ruby cutter/exe/%s " \
             "< <(printf '%%s\\n%%s' \"$CUTTER_GITHUB_TOKEN\" \"$CUTTER_APP_PRIVATE_KEY\")"

  def test_takes_the_releases_and_the_app_which_a_caller_must_give
    call = workflow.fetch(true).fetch("workflow_call")
    given = call.fetch("inputs").merge(call.fetch("secrets")).values_at("releases", "app-id", "app-environment",
                                                                        "app-private-key")

    assert_equal([true], given.map { it["required"] }.uniq)
  end

  def test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_leaves_no_shell_that_has_them
    assert_equal format(HANDOVER, self.class::NAME), publish.fetch("run")
  end

  def test_names_the_environment_with_the_key_and_creates_no_deployment_for_it
    assert_equal({ "name" => "${{ inputs.app-environment }}", "deployment" => false }, job.fetch("environment"))
  end

  def test_asks_for_no_permission_to_write_but_issues
    assert_equal({ "contents" => "read", "issues" => "write" }, job.fetch("permissions"))
  end
end
