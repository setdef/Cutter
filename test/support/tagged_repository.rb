# frozen_string_literal: true

require "fileutils"
require "tmpdir"

class TaggedRepository
  # git's settings for the one commit, so that it needs no identity from the
  # machine that runs the tests.
  SETTINGS = ["-c", "user.name=Ada", "-c", "user.email=ada@example.com"].freeze

  def self.open(files, tags)
    Dir.mktmpdir do |folder|
      write(folder, files)
      new(folder).commit.tag(tags)
      yield folder
    end
  end

  def self.write(folder, files)
    files.each do |path, text|
      file = File.join(folder, path)
      FileUtils.mkdir_p(File.dirname(file))
      # Each file holds the bytes a test gives it, line feeds alone
      # included, where Ruby on Windows would write a carriage return
      # before each.
      File.binwrite(file, text)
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
    git("init", "--quiet", "--initial-branch=trunk")
    git("add", "--all")
    git(*SETTINGS, "commit", "--quiet", "--allow-empty", "-m", "feat: start")
    self
  end

  def tag(names) = names.each { git("tag", it) }

  private

  def git(*) = system("git", *, chdir: @folder, exception: true)
end
