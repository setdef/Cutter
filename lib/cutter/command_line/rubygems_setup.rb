# frozen_string_literal: true

require_relative "relayed"

module Cutter
  module CommandLine
    class RubyGemsSetup
      def initialize(files, publisher, session)
        @files = files
        @publisher = publisher
        @session = session
      end

      def make(gem)
        problems = gem.push(@files, @session)
        # RubyGems.org trusts a workflow with a gem only once it has the gem.
        problems.empty? ? Relayed.told { @session.trust(gem.name, @publisher) } : problems.join("; ")
      end
    end
  end
end
