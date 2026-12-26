# frozen_string_literal: true

require_relative "place_step"
require_relative "version"

module Cutter
  class PlaceAuthors
    def initialize(past, authors, file)
      @past = past
      @authors = authors
      @path = file.path
      @texts = ->(commit) { file.readings(past.text(@path, commit).to_s).map(&:to_s) }
    end

    def chosen(version, commit)
      # The versions that a person wrote where the file states `version`: that
      # one, or one that Cutter then raised. What is left at the end stood
      # there at the release before already.
      older(commit, [version]).reject(&:empty?).map { Version.parse(it) }
    end

    private

    def older(commit, sought)
      change = @past.change(@path, commit) if sought.any?
      return sought unless change

      parent, still, wrote = step(change, sought)
      [*wrote, *older(parent, still)]
    end

    def step(change, sought)
      step = PlaceStep.new(@texts, change, sought)
      @authors.ours?(change) ? step.by_cutter : step.by_person
    end
  end
end
