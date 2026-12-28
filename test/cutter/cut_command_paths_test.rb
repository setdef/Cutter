# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"

class CutCommandPathsTest < CutRunTestCase
  LINKED = "#{GEM} is a symbolic link, or is in a folder that is one".freeze

  def test_keeps_the_mode_of_a_file
    entries("100755")
    cut

    assert_equal ["100755"], github.cut.first.files.values.map(&:first)
  end

  def test_writes_nothing_through_a_symbolic_link
    entries("120000")

    assert_uncut LINKED
  end

  def test_writes_nothing_through_a_folder_that_is_a_symbolic_link
    hold(entries: { SHA => {} })

    assert_uncut LINKED
  end

  def test_writes_nothing_into_a_workflow_file
    path = ".github/workflows/ci.yml"
    hold({ ".config/cutter.yml" => "version-files:\n  - {path: #{path}, before: 'v', after: ''}\n",
           path => "v0.3.2\n" })

    assert_uncut "#{path} is a workflow file, which the run's token can't change"
  end

  def test_writes_nothing_in_a_tree_that_github_lists_in_part
    hold(entries: { SHA => nil })

    assert_uncut "GitHub lists the tree of 4f2a9c1 only in part"
  end

  private

  def entries(mode) = hold(entries: { SHA => { GEM => Cutter::TreeEntry.new(mode, "blob", "0" * 40) } })

  def assert_uncut(fault)
    cut

    assert_equal [[], ""], [written, ran.commit]
    assert_includes ran.summary, "#{fault}, so Cutter can't write 0.4.0 into them in a commit that no branch holds"
  end
end
