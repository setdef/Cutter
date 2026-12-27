# frozen_string_literal: true

require "support/recipe_workflow"

module RecipeJobTests
  include RecipeWorkflow

  def test_runs_on_linux_alone
    assert_equal "ubuntu-24.04", job.fetch("runs-on")
  end

  def test_fails_no_run_for_a_branch_for_a_download
    excused = steps.transform_values { it["continue-on-error"] }.select { |_, value| value.is_a?(String) }

    assert_equal ["${{ github.ref_type == 'branch' }}"], excused.values.uniq
    assert_includes excused.keys, "Install Ruby"
  end

  def test_says_what_to_run_again_when_a_download_is_missing
    kind = self.class
    left = steps.fetch("Leave the #{kind::RECIPE} to a person")

    assert_includes left.fetch("run"), "run the #{kind::NAME} job of this run again"
  end
end
