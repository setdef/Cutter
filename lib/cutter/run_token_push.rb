# frozen_string_literal: true

require_relative "app_push"
require_relative "line_push"
require_relative "line_start"

module Cutter
  class RunTokenPush < LinePush
    def initialize(line, clone, carrier)
      super
      @answer = nil
    end

    def outcome(tried)
      return AppPush.new(line, clone, carrier, answer.problem.to_s).outcome(tried) if needs_app?

      settled(tried, answer.unpushed_or_denied(:raced, :failed)) { LineStart.new(line, carrier).after_push(it) }
    end

    private

    def needs_app?
      # GitHub refuses the run's token a push for other causes too, such as a
      # rule on the branch, and the App's token mustn't get past those.
      answer.refused? && carrier.workflows_differ?(line.tip, clone)
    end

    def answer = @answer ||= clone.push
  end
end
