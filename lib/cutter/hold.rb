# frozen_string_literal: true

require_relative "mainline_concern"
require_relative "release_concerns"

module Cutter
  class Hold
    def self.notice(message) = new(message, :notice)

    def self.app(message, tried = ReleaseConcerns::TAGGING)
      new(message, :notice, concerns: [ReleaseConcerns.app(message, tried)])
    end

    def self.mainline(message) = new(message, :warning, concerns: [MainlineConcern.of(message)])

    def self.warning(message) = new(message, :warning)

    def self.summary(message) = new(message, :summary)

    def self.released(branch)
      # What a run that releases its commit, or finishes a release, holds: a
      # release went out, so nothing keeps the branch from one, and a run for
      # it needs no App.
      new("", :released, cleared: [ReleaseConcerns::APP, MainlineConcern::KEY, ReleaseConcerns.branch_key(branch)])
    end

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

    def close(step, desk)
      # For a run that ends with it, having released and recorded nothing.
      tell(step) { step.output(published: false, record: false) }
      settle(desk)
    end

    # @dynamic concerns, cleared
    attr_reader :concerns, :cleared

    def parts = [self]

    def released? = @level == :released

    def said = [@level, @message]
  end
end
