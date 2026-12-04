# frozen_string_literal: true

require_relative "release_line"
require_relative "uncut_line"

module Cutter
  class TaggedLine
    def initialize(newest, project, github)
      @newest = newest
      @project = project
      @github = github
      @released_at = nil
    end

    def version = (@newest.version || Version::FIRST).line

    def stable? = version.stable?

    def branch = "#{@project.line_prefix}#{version.line_name}"

    def same_major?(other) = version.same_major?(other.version)

    def released_since?(time)
      # The release of the line's first version, X.Y.0, which may have none,
      # asked for once whatever rules ask.
      released = @released_at ||= { at: @github.published_at(@project.tag_of(version).to_s) }
      released.fetch(:at)&.then { it >= time } || false
    end

    def line(tips, kinds)
      return UncutLine.new(branch, @newest, version, kinds) unless tips.key?(branch)

      ReleaseLine.new(branch, tips.fetch(branch), version, kinds)
    end
  end
end
