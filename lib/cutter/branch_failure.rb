# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "github/error"
require_relative "hold"
require_relative "release_concerns"

module Cutter
  class BranchFailure
    def self.from(env) = new(env.fetch("GITHUB_REF_NAME"))

    def initialize(branch)
      @branch = branch
    end

    def guarding
      yield
    rescue GitHub::Error, GitFailure
      caught
    end

    def caught
      failure = $ERROR_INFO
      case failure
      when GitHub::Error, GitFailure then of(failure)
      else raise TypeError, "no failure of GitHub or git is being rescued"
      end
    end

    private

    def of(failure)
      return refused(failure) if failure.repeats?

      Hold.warning("#{failure}; a later run for #{@branch} releases what this one left")
    end

    def refused(failure)
      # Every later run gets the same answer, so a person hears of it.
      message = "#{failure}; no run for #{@branch} gets past this until you put the cause right"
      Hold.new(message, :warning, concerns: [ReleaseConcerns.branch(@branch, message)])
    end
  end
end
