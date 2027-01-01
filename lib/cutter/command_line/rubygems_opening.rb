# frozen_string_literal: true

require_relative "relayed"

module Cutter
  module CommandLine
    class RubyGemsOpening
      def initialize(gate, session, gems, tasks)
        @gate = gate
        @session = session
        @gems = gems
        @tasks = tasks
      end

      def open
        # What asks nothing comes first, and so does every download: the key's
        # time starts with the login.
        @gate.open
        @session.check
        @gems.fetch(@tasks.flat_map(&:assets))
        Relayed.refusing { @session.open }
      end

      def close = @session.close
    end
  end
end
