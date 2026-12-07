# frozen_string_literal: true

module Cutter
  class DeniedStatus
    # What git says on standard error when GitHub answers a request that sent
    # a token with 401.
    UNAUTHORIZED = /^fatal: Authentication failed for /

    # What git says when GitHub answers its first request with 404, as it
    # does for a repository the token may not read.
    MISSING = /^fatal: repository '.*' not found$/

    # What curl says of a status, which git adds to its own words.
    CURL = "The requested URL returned error: (401|403|404)"

    # What git says when a request fails with any other status, in the first
    # request or a later one, with the statuses that say the token may not
    # use the repository. Some curl versions add the status's reason phrase.
    FAILED = /^(?:fatal: unable to access '.*': |error: RPC failed; HTTP \d+ curl \d+ )#{CURL}\b/

    def initialize(err)
      @err = err
    end

    def code
      return 401 if UNAUTHORIZED.match?(@err)
      return 404 if MISSING.match?(@err)

      @err[FAILED, 1]&.to_i
    end
  end
end
