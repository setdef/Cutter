# frozen_string_literal: true

require "English"
require_relative "denied_status"
require_relative "git"

module Cutter
  class FetchAnswer
    def self.guarding(branch)
      yield
    rescue GitFailure
      denial = after($ERROR_INFO, branch).denied
      denial ? raise(FetchDenied, denial) : raise
    end

    def self.after(failure, branch) = new(failure.is_a?(GitFailure) ? failure.stderr : "", branch)

    def initialize(err, branch)
      @err = err
      @branch = branch
    end

    def denied
      code = DeniedStatus.new(@err).code
      "GitHub answered #{code} to the fetch of #{@branch}" if code
    end
  end
end
