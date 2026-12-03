# frozen_string_literal: true

require "fileutils"
require "tmpdir"
require "support/fast_import_stream"
require "support/repository_copy"

class ChangelogRepository
  def self.problems_of(*, **) = of(*, **, &:problems)

  def self.of(*commits, trunk: nil, &)
    holding(commits.map { it.is_a?(StreamCommit) ? it : StreamCommit.new(changelog: it) }, trunk:, &)
  end

  def self.holding(commits, trunk: nil)
    Dir.mktmpdir do |folder|
      repository = new(File.join(folder, "work"))
      repository.import(FastImportStream.new(commits, trunk))
      yield repository
    end
  end

  def initialize(folder)
    @folder = folder
  end

  def import(stream)
    FileUtils.mkdir_p(@folder)
    system("git", "init", "--quiet", "--initial-branch=main", @folder, exception: true)
    file = File.join(File.dirname(@folder), "import")
    File.binwrite(file, stream.to_s)
    system("git", "-C", @folder, "fast-import", "--quiet", in: file, exception: true)
  end

  def problems = CheckedFolder.new(@folder).problems

  def copy = RepositoryCopy.new(@folder)

  def shorts = IO.popen(["git", "-C", @folder, "rev-list", "--reverse", "--abbrev-commit", "main"], &:read).split
end
