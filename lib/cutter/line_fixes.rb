# frozen_string_literal: true

require_relative "line_outcome"
require_relative "line_push"
require_relative "red_line"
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
      tried.empty? ? held : tried.pushed { LinePush.for(@line, clone, @carrier).outcome(tried) }
    end

    private

    def attempts = TriedFixes.new(@line, lacking.to_h { [it, clone.carry(it)] })

    def clone = @clone ||= @carrier.clone_of(@line)

    def lacking
      # A fix that a commit of the line names, with the line that
      # `git cherry-pick -x` writes, is on the line, carried or reverted.
      commits = @carrier.github.commits(@released.commit, @line.branch)
      named = commits.flat_map { it.message.scan(RedLine::PICKED).flatten }
      clone.fixes("refs/tags/#{@released.tag}").select { @line.takes?(it) && !named.include?(it.sha) }
    end

    def held = LineOutcome.new(@line, "#{@line} lacks no fix released from trunk up to #{@released.tag}.")
  end
end
