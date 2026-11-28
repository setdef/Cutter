# frozen_string_literal: true

require "support/artifact_folder"

class ScratchRepository
  def self.open(tracked, untracked: {}, removed: [])
    ArtifactFolder.open(tracked.merge(untracked)) do |folder|
      new(folder).track(tracked.keys).remove(removed)
      yield folder
    end
  end

  def initialize(folder)
    @folder = folder
  end

  def track(paths)
    git("init", "--quiet")
    git("add", *paths)
    self
  end

  def remove(paths) = paths.each { |path| File.delete(File.join(@folder, path)) }

  private

  def git(*) = system("git", *, chdir: @folder, exception: true)
end
