# frozen_string_literal: true

require "test_helper"
require "support/cut_run_test_case"
require "support/patched_line"
require "support/zero_line"

class CutLineTest < CutRunTestCase
  def test_cuts_a_patch_on_a_release_branch
    line(PatchedLine::HELD, "1.0.0")
    cut(PatchedLine::NAME)

    assert_equal [CUT, "v1.0.1", [["chore: write v1.0.1 into the version files", ruby("1.0.1")]]], told
  end

  def test_cuts_a_patch_on_a_0_11_line
    zero = ZeroLine.new
    line(zero.held, "0.11.1")
    cut(zero.branch)

    assert_equal [CUT, "v0.11.2", [["chore: write v0.11.2 into the version files", ruby("0.11.2")]]], told
  end

  private

  def line(held, stated)
    files = { [".config/cutter.yml", SHA] => SETTINGS, [GEM, SHA] => ruby(stated) }
    @github = FakeGitHub.new(**held, files: held.fetch(:files).merge(files))
  end

  def told
    [*ran.outputs.values_at("commit", "tag"), github.cut.map { [it.message, it.files.dig(GEM, 1)] }]
  end
end
