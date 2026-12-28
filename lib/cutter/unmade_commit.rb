# frozen_string_literal: true

require_relative "hold"
require_relative "push_answer"
require_relative "release_concerns"

module Cutter
  class UnmadeCommit
    def initialize(branch, result)
      @branch = branch
      @result = result
    end

    def hold
      case @result
      when PushAnswer::RACED then Hold.later("#{@branch} moved under every try to push to it")
      when PushAnswer::FAILED then Hold.later("git push failed")
      when String then stuck("#{@result}, so Cutter releases nothing from #{@branch}")
      else @result
      end
    end

    private

    def stuck(message) = Hold.new(message, :warning, concerns: [ReleaseConcerns.branch(@branch, message)])
  end
end
