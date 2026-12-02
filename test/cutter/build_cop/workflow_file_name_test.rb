# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopWorkflowFileNameTest < BisectTestCase
  # A workflow file whose path holds Markdown and a line break, as a caller's
  # may, and the path as the summary has to show it.
  PATH = ".github/workflows/_x_<b>\n# Heading.yml"
  SHOWN = ".github/workflows/\\_x\\_\\<b\\> \\# Heading.yml"

  def test_shows_the_path_a_commit_it_would_revert_changes_as_the_text_it_is
    hold(trunk: [PASSED, BROKE], files: { BROKE.sha => [PATH] })

    assert_includes decision.summary, "it changes #{SHOWN}, and GitHub refuses a push"
  end

  def test_shows_the_path_a_batch_it_would_bisect_changes_as_the_text_it_is
    hold(files: { THIRD.sha => [PATH] })

    assert_includes decision.summary, "#{THIRD.short} changes #{SHOWN}, so a `bisect/` branch"
  end
end
