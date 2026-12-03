# frozen_string_literal: true

require "fileutils"
require "support/fast_import_stream"
require "support/stray_commit"

class FastImport
  def initialize(folder)
    @folder = folder
  end

  def commits(commits)
    FileUtils.mkdir_p(@folder)
    system("git", "init", "--quiet", "--initial-branch=main", @folder, exception: true)
    # A commit that names another has to wait for its SHA, which exists once
    # the commits before it do, so each such commit starts a new run.
    commits.each_with_index.slice_before { |commit, _| commit.reverts }.each { |run| import(run) }
  end

  def shas = IO.popen(["git", "-C", @folder, "rev-list", "--reverse", "--branches"], &:read).split

  def sha(commit)
    # A test names a commit by its number, by its SHA, or as a Stray.
    case commit
    when Integer then shas.fetch(commit)
    when Stray then StrayCommit.new(@folder, shas).sha(commit)
    else commit
    end
  end

  private

  def import(run)
    file = File.join(File.dirname(@folder), "import")
    File.binwrite(file, FastImportStream.new(run.map(&:first), run.first.last, shas).to_s)
    system("git", "-C", @folder, "fast-import", "--quiet", in: file, exception: true)
  end
end
