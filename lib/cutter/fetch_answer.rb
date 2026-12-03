# frozen_string_literal: true

require "English"
require_relative "git"

module Cutter
  class FetchAnswer
    # What git says on standard error when GitHub answers its request with
    # 401 for a token it was given: git sends the token and gets a 401.
    UNAUTHORIZED = /^fatal: Authentication failed for /

    # What git says when GitHub answers its first request with 404, as it
    # does for a repository the token may not read.
    MISSING = /^fatal: repository '.*' not found$/

    # What curl says of a status, which git adds to its own words.
    CURL = "The requested URL returned error: (401|403|404)"

    # What git says when a request fails with any other status, in the first
    # request or a later one, with the statuses that say the token may not
    # read the repository. Some curl versions add the status's reason phrase.
    FAILED = /^(?:fatal: unable to access '.*': |error: RPC failed; HTTP \d+ curl \d+ )#{CURL}\b/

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
      code = status
      "GitHub answered #{code} to the fetch of #{@branch}" if code
    end

    private

    def status
      return 401 if UNAUTHORIZED.match?(@err)
      return 404 if MISSING.match?(@err)

      @err[FAILED, 1]&.to_i
    end
  end
end
