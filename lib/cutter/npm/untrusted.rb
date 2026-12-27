# frozen_string_literal: true

require_relative "connecting"
require_relative "problem"

module Cutter
  module Npm
    class Untrusted < Problem
      def self.of(names, caller) = names.empty? ? [] : [new(names, caller)]

      def initialize(names, caller)
        super("npm doesn't let #{caller} publish #{names.join(', ')}, so Cutter published nothing")
        @command = Connecting.command(names)
      end

      def remedy
        <<~TEXT.chomp
          npm answers so when nobody has set the workflow up for a package, and when a setup published nothing for 2 days, after which npm forgets it. Do both, the second within 2 days of the first:

          1. In a clone of the repository, run:

             ```sh
             #{@command}
             ```

          2. Run the `npm` job of the run named below again.
        TEXT
      end
    end
  end
end
