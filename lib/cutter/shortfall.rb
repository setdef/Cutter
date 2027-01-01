# frozen_string_literal: true

require_relative "prose"
require_relative "waiting_file"

module Cutter
  class Shortfall
    def initialize(found)
      @waiting = found.filter_map { it.name if it.is_a?(WaitingFile) }
      @refused = found.grep(String, &:to_s)
    end

    # @dynamic waiting, refused
    attr_reader :waiting, :refused

    def empty? = refused.empty? && waiting.empty?

    def each(&) = refused.each(&)

    def lines = refused + held_back

    private

    def held_back
      return [] if waiting.empty?

      ["RubyGems.org's limit on pushes is reached, so Cutter didn't push #{Prose.list(waiting)}, " \
       "which can go up later"]
    end
  end
end
