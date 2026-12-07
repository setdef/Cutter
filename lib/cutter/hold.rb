# frozen_string_literal: true

require_relative "release_concerns"

module Cutter
  class Hold
    def self.notice(message) = new(message, :notice)

    def self.app(message, tried = ReleaseConcerns::TAGGING)
      new(message, :notice, concerns: [ReleaseConcerns.app(message, tried)])
    end

    def self.warning(message) = new(message, :warning)

    def self.summary(message) = new(message, :summary)

    def initialize(message, level, concerns: [], cleared: [])
      @message = message
      @level = level
      # What a person hears of, and what is gone, in the run's issues.
      @concerns = concerns
      @cleared = cleared
    end

    def tell(step)
      case @level
      when :notice then step.notice(@message)
      when :warning then step.note(@message, @message)
      when :summary then step.summarize(@message)
      when :released then return
      end
      # What the run does when it releases nothing.
      yield
    end

    def settle(desk) = desk.settle(@concerns, @cleared, 0)

    # @dynamic concerns, cleared
    attr_reader :concerns, :cleared

    def released? = @level == :released

    def said = [@level, @message]

    # What a run that releases its commit, or finishes a release, holds: a
    # release went out, so a run for a branch needs no App for one.
    RELEASED = new("", :released, cleared: [ReleaseConcerns::APP])
  end
end
