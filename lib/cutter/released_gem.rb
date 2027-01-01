# frozen_string_literal: true

require_relative "gem_file"
require_relative "gem_naming"
require_relative "platform_gems_first"

module Cutter
  class ReleasedGem
    class Untold
      def summarize(_text) = nil

      def notice(_message) = nil
    end

    UNTOLD = Untold.new

    def self.of(version, files)
      GemNaming.new(version).by_gem(files).map { |name, of_name| new(name, version, of_name) }
    end

    def initialize(name, version, files)
      @name = name
      @version = version
      @files = files
      @naming = GemNaming.new(version)
    end

    # @dynamic name, version
    attr_reader :name, :version

    def assets = @files

    def without(held)
      # A file named for another version stays, whatever RubyGems.org has: the
      # build that made it left its platform without a gem of this version.
      ours = held.select { @naming.versioned?(it) }
      ReleasedGem.new(name, version, @files.reject { ours.include?(it.name) })
    end

    def files = @files.map(&:name)

    def named? = files.any? { @naming.versioned?(it) }

    def push(files, registry, step = UNTOLD)
      # RubyGems and Bundler take the gem for the platform ruby wherever the
      # version has none for the computer's platform, so it goes up last, and
      # only once all the others are there.
      platforms, for_ruby = @naming.ruby_apart(name, @files)
      PlatformGemsFirst.new(gem_files(platforms, step), gem_files(for_ruby, step)).push(files, registry)
    end

    private

    def gem_files(found, step)
      found.to_h { [it.name, GemFile.new(it, @naming.spelled, step)] }
    end
  end
end
