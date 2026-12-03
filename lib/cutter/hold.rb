# frozen_string_literal: true

module Cutter
  class Hold
    def self.notice(message) = new(message, :notice)

    def self.warning(message) = new(message, :warning)

    def self.summary(message) = new(message, :summary)

    def initialize(message, level)
      @message = message
      @level = level
    end

    def tell(step)
      case @level
      when :notice then step.notice(@message)
      when :warning then step.note(@message, @message)
      when :summary then step.summarize(@message)
      end
    end
  end
end
