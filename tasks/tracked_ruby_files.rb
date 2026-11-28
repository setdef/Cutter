# frozen_string_literal: true

require "open3"

class TrackedRubyFiles
  NAMES = %w[Rakefile Gemfile Steepfile].freeze
  SHEBANG = /\A#!.*\bruby\b/

  def initialize(directory)
    @directory = directory
  end

  def paths
    tracked.select { |path| File.file?(File.join(@directory, path)) && ruby?(path) }
  end

  private

  def tracked
    # Git, not a glob, so that a new folder is covered and nothing untracked,
    # such as a bundle or a build, is read.
    listing, error, status = Open3.capture3("git", "-C", @directory, "ls-files", "-z")
    # An empty list would pass every check that reads these files.
    raise "git ls-files failed in #{@directory}: #{error}" unless status.success?

    listing.split("\0")
  end

  def ruby?(path)
    path.end_with?(".rb") || NAMES.include?(File.basename(path)) || shebang?(path)
  end

  def shebang?(path)
    first_line = File.open(File.join(@directory, path), "rb") { |file| file.gets("\n", 256) }
    SHEBANG.match?(first_line.to_s)
  end
end
