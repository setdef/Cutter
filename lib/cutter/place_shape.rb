# frozen_string_literal: true

module Cutter
  class PlaceShape
    BOTH = "has both a path and paths: give one or the other"
    NEITHER = "has no path and no paths"
    # What is wrong with each set of these keys that gives no one place.
    PROBLEMS = { "path paths kind" => BOTH, "path paths" => BOTH, "" => NEITHER, "kind" => NEITHER,
                 "paths kind" => "has paths and a kind: give a kind with a path, and before and after with paths" }
               .freeze

    def initialize(declaration, path)
      @given = %w[path paths kind].select { declaration.key?(it) }
      @path = path
    end

    def problem = PROBLEMS[@given.join(" ")]&.then { @path.problem(it) }
  end
end
