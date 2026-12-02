# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class BuildCopConflictFileNameTest < BuildCopTestCase
  def test_shows_the_paths_a_revert_conflicts_in_as_the_text_they_are
    @clones = FakeClones.new(conflicts: ["lib/_a_<b>.rb", "docs/x\n# Heading.md"])

    assert_includes decision.summary, "it conflicts in lib/\\_a\\_\\<b\\>.rb and docs/x \\# Heading.md. trunk stays red"
  end
end
