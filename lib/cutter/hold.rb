# frozen_string_literal: true

require_relative "mainline_concern"

module Cutter
  class Hold
    def self.notice(message) = new(message, :notice)

    def self.mainline(message) = new(message, :warning, concerns: [MainlineConcern.of(message)])

    def self.warning(message) = new(message, :warning)

    def self.later(message) = warning("#{message}, so this run releases nothing. A later run does.")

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
      end
      # What the run does when it releases nothing.
      yield
    end

    def keep(_path)
      # The release job of a run that it holds needs to know nothing of it.
      nil
    end

    def settle(desk) = desk.settle(@concerns, @cleared, 0)

    # @dynamic concerns, cleared
    attr_reader :concerns, :cleared
  end
end
