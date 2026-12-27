# frozen_string_literal: true

require "test_helper"
require "support/cut_test_case"
require "support/patched_line"
require "support/zero_line"

class CutLineReleaseTest < CutTestCase
  def test_releases_a_patch_from_a_commit_cut_on_a_release_branch
    run_line(PatchedLine::HELD, PatchedLine::NAME, %w[1.0.0 1.0.1])

    assert_equal [["v1.0.1", CUT]], created
  end

  def test_releases_a_patch_from_a_commit_cut_on_a_0_11_line
    line = ZeroLine.new
    run_line(line.held, line.branch, %w[0.11.1 0.11.2])

    assert_equal [["v0.11.2", CUT]], created
  end

  private

  def run_line(held, branch, versions)
    after = versions.last
    @github = FakeGitHub.new(jobs: PASSED, **held, files: held.fetch(:files).merge(*stating(held, versions)),
                             commits: { CUT => ["chore: write v#{after} into the version files", [SHA]] })
    run_untagged({ "GITHUB_REF_NAME" => branch }, record: { cut: CUT, tags: ["v#{after}"] })
  end

  def stating(held, versions)
    # The files of the run's commit and of the one that was cut from it.
    settings = { ".config/cutter.yml" => SETTINGS, "CHANGELOG.md" => held.dig(:files, ["CHANGELOG.md", SHA]) }
    [SHA, CUT].zip(versions).map { |commit, stated| at(commit, { **settings, GEM => version(stated) }) }
  end

  def created = github.created.map { [it.tag, it.commit] }
end
