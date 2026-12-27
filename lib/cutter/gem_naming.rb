# frozen_string_literal: true

require_relative "version_spelling"

module Cutter
  class GemNaming
    # A gem's name, as RubyGems allows one.
    NAME = /[A-Za-z0-9._-]+?/

    # A version other than the release's, as a file's name may carry.
    VERSION = /\d+(?:\.[0-9A-Za-z]+)+/

    def initialize(version)
      # RubyGems names a gem of a pre-release for its own spelling of the
      # version, such as 2.0.0.pre.beta.1.
      @spelled = VersionSpelling::RUBYGEMS.spelled(version)
      # `gem build` names a file for the gem's name, its version, and, for a
      # gem of one platform, the platform.
      platform = /(?:-[^-].*)?/
      spelled = Regexp.escape(@spelled)
      @named = /\A#{NAME}-#{spelled}#{platform}\.gem\z/
      # A build that stated another version still made a gem of that name.
      @gem = /\A(#{NAME})-(?:#{spelled}|#{VERSION})#{platform}\.gem\z/
    end

    # @dynamic spelled
    attr_reader :spelled

    def by_gem(files) = files.group_by { gem_of(it.name) }

    def versioned?(file) = @named.match?(file)

    def ruby_apart(gem, files)
      for_ruby = "#{gem}-#{@spelled}.gem"
      files.partition { it.name != for_ruby }
    end

    private

    def gem_of(file) = file[@gem, 1] || file
  end
end
