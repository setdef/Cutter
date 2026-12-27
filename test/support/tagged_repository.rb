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

  def beside(*commits)
    # Commits that trunk doesn't hold, each on the one before, the first on
    # trunk's tip: the subject of each, and its annotated tag.
    git("switch", "--quiet", "--detach")
    commits.each_slice(2) { |subject, tag| empty(subject).annotate(tag) }
    git("switch", "--quiet", "trunk")
    self
  end

  def onward = empty("feat: go on")

  def shallow(subject, tag)
    # As #beside, in a clone whose history ends at the tagged commit.
    beside(subject, tag)
    File.write(File.join(@folder, ".git", "shallow"), commit_of(tag))
  end

  protected

  def annotate(name)
    git(*SETTINGS, "tag", "--annotate", "-m", name, name)
    self
  end

  private

  def empty(subject)
    git(*SETTINGS, "commit", "--quiet", "--allow-empty", "-m", subject)
    self
  end

  def commit_of(tag) = IO.popen(["git", "-C", @folder, "rev-parse", "#{tag}^{commit}"], &:read)

  def git(*) = system("git", *, chdir: @folder, exception: true)
end
