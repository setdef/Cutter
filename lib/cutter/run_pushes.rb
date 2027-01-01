# frozen_string_literal: true

require_relative "rubygems/push_limit"
require_relative "shortfall"
require_relative "unpublished_gems"

module Cutter
  class RunPushes
    def initialize(files, catalog, registry)
      @files = files
      @catalog = catalog
      # RubyGems.org counts all of a run's pushes together, so the run has one.
      @limit = RubyGems::PushLimit.new(registry)
      @shortfalls = {}
    end

    def push(release)
      @shortfalls[release] = Shortfall.new(release.push(@files, @catalog, @limit))
    end

    def waiting = @shortfalls.reject { |_release, shortfall| shortfall.waiting.empty? }.keys

    def tell(step)
      said = UnpublishedGems.waiting(@shortfalls.values)
      step.note(said, said) if said
    end
  end
end
