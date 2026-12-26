# frozen_string_literal: true

require_relative "higher_files"
require_relative "hold"
require_relative "release_concerns"
require_relative "stated_files"
require_relative "unwritable_files"
require_relative "version"

module Cutter
  class VersionStand
    def initialize(tag, stated)
      @tag = tag
      @stated = stated
    end

    def needed? = !other.empty?

    def versions = @stated.versions

    def files = @stated.files

    def ahead? = !ahead.empty?

    def ahead_said(commit) = HigherFiles.new(ahead).said(@tag, commit[0, 7])

    def unwritable(short)
      problem = UnwritableFiles.new(@stated, self, version).problem(short)
      Hold.new(problem, :warning, concerns: [ReleaseConcerns.release(@tag, problem)]) if problem
    end

    def to_s = "#{@stated} don't all state #{version}: #{StatedFiles.said(other)}"

    private

    def ahead = @stated.ahead_of(Version.parse(version))

    def version = @tag.version.to_s

    def other = @stated.other_than(Version.parse(version))
  end
end
