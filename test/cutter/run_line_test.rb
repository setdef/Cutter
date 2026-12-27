# frozen_string_literal: true

require "test_helper"
require "cutter/package"
require "cutter/project"
require "cutter/run_line"

class RunLineTest < Minitest::Test
  def initialize(name)
    super
    @project = Cutter::Project.new("CHANGELOG.md")
  end

  def test_passes_a_patch_of_the_line
    assert_nil problem("release/0.11", "v0.11.2")
  end

  def test_stops_every_other_version_on_a_0_11_line
    %w[v0.11.0 v0.12.0 v0.12.1 v0.1.1 v1.0.0].each do |name|
      assert_equal "a run for release/0.11 releases only patches of 0.11", problem("release/0.11", name), name
    end
  end

  def test_passes_only_a_patch_of_the_line_for_a_package_too
    @project = Cutter::Package.new("invoice/", "CHANGELOG.md")

    assert_equal([nil, "a run for invoice/release/0.11 releases only patches of 0.11"],
                 %w[invoice/v0.11.2 invoice/v0.12.0].map { problem("invoice/release/0.11", it) })
  end

  def test_leaves_every_other_branch_to_the_branch_the_commit_is_on
    ["trunk", "release/1.0", "receipt/release/0.11"].each { assert_nil problem(it, "v0.12.0"), it }
  end

  private

  def problem(branch, tag) = Cutter::RunLine.new(@project, branch).problem(@project.tag(tag))
end
