# frozen_string_literal: true

require_relative "gem_file"
require_relative "version_spelling"

module Cutter
  class ReleasedGem
    class Untold
      def summarize(_text) = nil

      def notice(_message) = nil
    end

    UNTOLD = Untold.new

    # A gem's name, as RubyGems allows one.
    NAME = /[A-Za-z0-9._-]+?/

    def self.of(version, files)
      spelled = VersionSpelling::RUBYGEMS.spelled(version)
      # `gem build` names a file for the gem's name, its version, and, for a
      # gem of one platform, the platform. A file that isn't named so is on
      # its own.
      named = /\A(#{NAME})-#{Regexp.escape(spelled)}(?:-[^-].*)?\.gem\z/
      files.group_by { it.name[named, 1] || it.name }.map { |name, of_name| new(name, version, of_name) }
    end

    def initialize(name, version, files)
      @name = name
      @version = version
      @files = files
    end

    # @dynamic name, version
    attr_reader :name, :version

    def without(held) = ReleasedGem.new(name, version, @files.reject { held.include?(it.name) })

    def files = @files.map(&:name)

    def named? = @files.any? { it.name.start_with?("#{name}-#{spelled}") }

    def push(files, registry, step = UNTOLD)
      @files.filter_map { GemFile.new(it, spelled, step).push(files, registry) }
    end

    private

    def spelled
      # RubyGems names a gem of a pre-release for its own spelling of the
      # version, such as 2.0.0.pre.beta.1.
      VersionSpelling::RUBYGEMS.spelled(version)
    end
  end
end
