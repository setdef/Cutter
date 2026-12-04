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

  def shallow(depth, filter: nil)
    clone = File.join(File.dirname(@folder), "shallow")
    options = ["--quiet", "--depth", depth.to_s, *filtering(filter)]
    system("git", "-C", @folder, "clone", *options, "file://#{@folder}", clone, exception: true)
    CheckedFolder.new(clone)
  end

  def partial(filter, holding: nil)
    clone = File.join(File.dirname(@folder), "partial")
    system("git", "-C", @folder, "clone", "--quiet", *filtering(filter), "file://#{@folder}", clone, exception: true)
    # A clone with a filter holds the files of its checkout and no others, so
    # the revision `holding` names has its changelog fetched.
    fetch(clone, holding) if holding
    CheckedFolder.new(clone)
  end

  def worktree
    tree = File.join(File.dirname(@folder), "tree")
    system("git", "-C", @folder, "worktree", "add", "--quiet", "--detach", tree, exception: true)
    CheckedFolder.new(tree)
  end

  private

  def fetch(clone, revision)
    system("git", "-C", clone, "cat-file", "blob", "#{revision}:CHANGELOG.md", out: File::NULL, exception: true)
  end

  def filtering(filter)
    return [] unless filter

    # A clone with a filter is a partial clone, which asks its origin for any
    # object it lacks. The origin has to allow that for the clone to be made.
    system("git", "-C", @folder, "config", "uploadpack.allowFilter", "true", exception: true)
    system("git", "-C", @folder, "config", "uploadpack.allowAnySHA1InWant", "true", exception: true)
    ["--filter=#{filter}"]
  end
end
