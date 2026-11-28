# frozen_string_literal: true

require_relative "tag_check"

module Cutter
  class RecordedTag < TagCheck
    def initialize(github, tag, trunk)
      super(github, tag)
      @trunk = trunk
      @answers = {}
    end

    def problem
      "GitHub has a release #{tag} already" if published? && recorded?
    end

    def published? = @answers.fetch(:published) { @answers[:published] = github.release?(tag.to_s) }

    private

    def recorded? = @trunk.released?(tag.version)
  end
end
