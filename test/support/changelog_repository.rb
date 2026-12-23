# frozen_string_literal: true

require "tmpdir"
require "support/fast_import"
require "support/repository_copy"
require "support/working_copy"
require "tasks/git_history"

class ChangelogRepository
  def self.problems_of(*, **) = of(*, **, &:problems)

  def self.reverted_text_of(*commits, commit:, onto:) = of(*commits) { it.reverted_text(commit, onto) }

  def self.of(*commits, trunk: nil, &)
    holding(commits.map { it.is_a?(StreamCommit) ? it : StreamCommit.new(changelog: it) }, trunk:, &)
  end

  def self.holding(commits, trunk: nil)
    Dir.mktmpdir do |folder|
      repository = new(File.join(folder, "work"))
      repository.import(commits)
      repository.trunk_at(trunk) if trunk
      yield repository
    end
  end

  def initialize(folder)
    @folder = folder
    @import = FastImport.new(folder)
  end

  def import(commits)
    @import.commits(commits)
    working_copy.check_out
  end

  def working_copy = WorkingCopy.new(@folder)

  def trunk_at(number)
    system("git", "-C", @folder, "update-ref", "refs/remotes/origin/trunk", @import.shas.fetch(number), exception: true)
  end

  def problems = CheckedFolder.new(@folder).problems

  def reverted_text(commit, onto)
    history = GitHistory.new(@folder)
    tree = history.reverted(sha(commit), sha(onto))
    tree && history.file_at(tree, ChangelogCommit::PATH)
  end

  def copy = RepositoryCopy.new(@folder)

  def shorts = IO.popen(["git", "-C", @folder, "rev-list", "--reverse", "--abbrev-commit", "main"], &:read).split

  private

  def sha(commit) = @import.sha(commit)
end
