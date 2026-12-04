# frozen_string_literal: true

require "fileutils"
require "json"
require_relative "build_stamp"
require_relative "pinned_release"
require_relative "release_number"

class AppSource
  SHIPPED = %w[exe/cutter lib LICENSES].freeze
  DISPATCH = "lib/cutter/command_line/dispatch.rb"
  SETTINGS = "build/fledge.yml"

  def initialize(root, version, commit)
    @root = root
    @release = (ReleaseNumber.new(version).to_s unless version.empty?)
    @commit = commit
    return if PinnedRelease::COMMIT.match?(commit)

    raise ArgumentError, "a commit is 40 lowercase hexadecimal digits, not #{commit.inspect}"
  end

  def write(folder)
    SHIPPED.each { copy(it, folder) }
    stamp(File.join(folder, DISPATCH))
    File.binwrite(File.join(folder, "fledge.yml"), settings)
  end

  private

  def copy(path, folder)
    target = File.join(folder, path)
    FileUtils.mkdir_p(File.dirname(target))
    FileUtils.cp_r(File.join(@root, path), target)
  end

  def stamp(path)
    stamps = [BuildStamp.new('VERSION = "unreleased"', "VERSION = #{version.dump}"),
              BuildStamp.new("COMMIT = nil", "COMMIT = #{@commit.dump}")]
    # Bytes in and out, so that Ruby on Windows writes no carriage returns.
    File.binwrite(path, stamps.reduce(File.binread(path)) { |text, stamp| stamped(text, stamp) })
  end

  def stamped(text, stamp) = stamp.on(text) || raise("#{DISPATCH} has no line #{stamp} to stamp")

  def version = @release || @commit[0, 7].to_s

  def settings
    text = File.binread(File.join(@root, SETTINGS))
    @release ? "#{text}version: #{JSON.generate(@release)}\n" : text
  end
end
