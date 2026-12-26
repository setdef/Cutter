# frozen_string_literal: true

require_relative "line_outcome"
require_relative "picked_fixes"
require_relative "red_line"
require_relative "run_token_push"
require_relative "tried_fixes"

module Cutter
  class LineFixes
    def initialize(line, released, carrier)
      @line = line
      @released = released
      @carrier = carrier
      @clone = nil
    end

    def outcome
      return held unless @carrier.github.lacks?(@line.tip, @released.commit)

      tried = attempts
      tried.empty? ? held : tried.pushed { RunTokenPush.new(@line, clone, @carrier).outcome(tried) }
    end

    private

    def attempts = TriedFixes.new(@line, lacking.to_h { [it, clone.carry(it)] })

    def clone = @clone ||= @carrier.clone_of(@line)

    def lacking = picked.lacking(@line.taken(clone.fixes("refs/tags/#{@released.tag}")))

    def picked = PickedFixes.new(@carrier.github.commits(@released.commit, @line.head))

    def held
      LineOutcome.new(@line, "#{@line} lacks no fix of the kinds it takes, released from trunk up to #{@released.tag}.")
    end
  end
end
