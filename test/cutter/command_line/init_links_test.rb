# frozen_string_literal: true

require "test_helper"
require "support/init_workflows_test_case"
require "support/symbolic_links"

class InitLinksTest < InitWorkflowsTestCase
  # What cutter init says of a workflow it reads through a symbolic link.
  LINKED = "cutter: .github/workflows/ci.yml is a symbolic link, or is in a folder that is one, and cutter init " \
           "reads no workflow through one\n"

  def initialize(name)
    super
    # A folder that a symbolic link may point at, which holds a workflow
    # that calls the build cop.
    add("elsewhere/ci.yml" => BUILD_COP)
  end

  def test_writes_no_file_through_a_settings_folder_that_is_a_symbolic_link
    open_repository do |root|
      SymbolicLinks.make(root, ".config" => "elsewhere")

      assert_equal [[2, "", "cutter: can't write .config/cutter.yml: .config is a symbolic link, and cutter init " \
                            "writes no file through one\n"], ["ci.yml"]],
                   [cutter("init", "-C", root), Dir.children(File.join(root, "elsewhere"))]
    end
  end

  def test_reads_no_workflow_that_is_a_symbolic_link
    add(".github/workflows/keep" => "")

    assert_equal [2, "", LINKED], linked(".github/workflows/ci.yml" => "elsewhere/ci.yml")
  end

  def test_reads_no_workflow_in_a_folder_that_is_a_symbolic_link
    add(".github/keep" => "")

    assert_equal [2, "", LINKED], linked(".github/workflows" => "elsewhere")
  end

  private

  def linked(links)
    open_repository do |root|
      SymbolicLinks.make(root, links)
      cutter("init", "-C", root)
    end
  end
end
