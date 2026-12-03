# frozen_string_literal: true

require "tasks/dated_changelog_check"

# A folder of a repository, where the check can run.
CheckedFolder = Data.define(:path) do
  def problems = DatedChangelogCheck.new(path).problems
end

class RepositoryCopy
  def initialize(folder)
    @folder = folder
  end

  def shallow(depth)
    clone = File.join(File.dirname(@folder), "shallow")
    system("git", "-C", @folder, "clone", "--quiet", "--depth", depth.to_s, "file://#{@folder}", clone, exception: true)
    CheckedFolder.new(clone)
  end

  def worktree
    tree = File.join(File.dirname(@folder), "tree")
    system("git", "-C", @folder, "worktree", "add", "--quiet", "--detach", tree, exception: true)
    CheckedFolder.new(tree)
  end
end
