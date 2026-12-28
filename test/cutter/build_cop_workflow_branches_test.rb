# frozen_string_literal: true

require "test_helper"
require "yaml"

class BuildCopWorkflowBranchesTest < Minitest::Test
  INPUT = YAML.safe_load_file(File.expand_path("../../.github/workflows/build-cop.yml", __dir__))
              .fetch(true).fetch("workflow_call").fetch("inputs").fetch("branches").freeze

  def test_leaves_the_input_empty_unless_the_caller_lists_some_branches
    # The build cop can't tell a default that names a branch from the same
    # words that a caller wrote.
    assert_empty INPUT.fetch("default")
  end

  def test_cutters_own_build_cop_guards_the_branches_it_guards_by_default
    # Cutter carries fixes onto its release branches, where only the build cop
    # takes back one whose CI run fails.
    caller = YAML.safe_load_file(File.expand_path("../../.github/workflows/trunk-build-cop.yml", __dir__))

    refute caller.dig("jobs", "build-cop", "with").key?("branches")
  end
end
