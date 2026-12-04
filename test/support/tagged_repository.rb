# frozen_string_literal: true

require "support/artifact_folder"

class TaggedRepository
  # git's settings for the one commit, so that it needs no identity from the
  # machine that runs the tests.
  SETTINGS = ["-c", "user.name=Ada", "-c", "user.email=ada@example.com"].freeze

  def self.open(files, tags)
    ArtifactFolder.open(files) do |folder|
      new(folder).commit.tag(tags)
      yield folder
    end
  end

  def self.read(root, path)
    file = File.join(root, path)
    File.binread(file) if File.exist?(file)
  end

  def initialize(folder)
    @folder = folder
  end

  def commit
    git("init", "--quiet")
    git("add", "--all")
    git(*SETTINGS, "commit", "--quiet", "--allow-empty", "-m", "feat: start")
    self
  end

  def tag(names) = names.each { git("tag", it) }

  private

  def git(*) = system("git", *, chdir: @folder, exception: true)
end
