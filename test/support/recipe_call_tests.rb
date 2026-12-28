# frozen_string_literal: true

require "support/recipe_workflow"

module RecipeCallTests
  include RecipeWorkflow

  HANDOVER = "exec env -u CUTTER_GITHUB_TOKEN -u %<key>s ruby cutter/exe/%<name>s " \
             "< <(printf '%%s\\n%%s' \"$CUTTER_GITHUB_TOKEN\" \"$%<key>s\")"

  def test_takes_the_releases_and_the_key_which_a_caller_must_give
    call = workflow.fetch(true).fetch("workflow_call")
    given = call.fetch("inputs").merge(call.fetch("secrets")).values_at("releases", self.class::KEY)

    assert_equal([true, true], given.map { it["required"] })
  end

  def test_hands_the_token_and_the_key_to_ruby_on_standard_input_and_leaves_no_shell_that_has_them
    assert_equal handover, publish.fetch("run")
  end

  private

  def handover
    kind = self.class
    format(HANDOVER, key: "CUTTER_#{kind::KEY.tr('-', '_').upcase}", name: kind::NAME)
  end
end
