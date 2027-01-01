# frozen_string_literal: true

require_relative "prose"
require_relative "waiting_file"

module Cutter
  class MissingPlatforms
    def initialize(problems)
      @problems = problems
    end

    def none? = @problems.empty?

    def hold(name)
      # Behind files that only wait for RubyGems.org's limit, it waits for
      # that limit too.
      return WaitingFile.new(name) if @problems.values.all?(WaitingFile)

      "Cutter didn't push #{name}, which RubyGems would install on a computer whose platform's gem is missing. " \
        "It goes up once RubyGems.org has #{Prose.list(@problems.keys)}."
    end
  end
end
