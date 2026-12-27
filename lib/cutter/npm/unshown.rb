# frozen_string_literal: true

require_relative "lookout"
require_relative "problem"

module Cutter
  module Npm
    class Unshown < Problem
      def initialize(package)
        super("npm took #{package}, and hasn't shown it after #{Lookout::LIMIT / 60} minutes")
      end

      def remedy
        "npm shows a package some time after it takes it. Once npm shows the ones that the lines under What " \
          "happened name, run the `npm` job of the run named below again. That finishes the release."
      end
    end
  end
end
