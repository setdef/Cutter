# frozen_string_literal: true

require_relative "../rubygems/push_limit"
require_relative "../shortfall"
require_relative "relayed"

module Cutter
  module CommandLine
    class RubyGemsSetup
      def initialize(files, publisher, session)
        @files = files
        @publisher = publisher
        @session = session
        # One for every gem that the command sets up.
        @registry = RubyGems::PushLimit.new(session)
      end

      def make(gem)
        shortfall = Shortfall.new(gem.push(@files, @registry))
        # RubyGems.org trusts a workflow with a gem only once it has the gem.
        shortfall.empty? ? Relayed.told { @session.trust(gem.name, @publisher) } : shortfall.lines.join("; ")
      end
    end
  end
end
