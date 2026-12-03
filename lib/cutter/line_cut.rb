# frozen_string_literal: true

require_relative "cutting"
require_relative "project_tags"
require_relative "release_line"

module Cutter
  class LineCut
    def initialize(carrier, project)
      @carrier = carrier
      @project = project
    end

    def outcome(released)
      version = released.version || Version::FIRST
      line = line_before(version) if version.starts_line?
      line ? [Cutting.new(line, @carrier).outcome] : []
    end

    private

    def line_before(version)
      # A minor version's line begins when a newer minor releases, from the
      # newest tag of that minor, which is the highest tag below the newer.
      newest = ProjectTags.new(@carrier.github, @project).below(version.line).first
      newest&.then { ReleaseLine.of(it, @project.line_prefix) }
    end
  end
end
