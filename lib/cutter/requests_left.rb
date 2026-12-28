# frozen_string_literal: true

require_relative "github/error"

module Cutter
  class RequestsLeft
    # The most requests that a release takes of GitHub, beside one for each
    # of its files, and that its record and the carrying of its fixes take
    # after it, in a repository of some hundred releases.
    RELEASE = 14
    RECORD = 18
    # What other workflows of the repository may take meanwhile, and what a
    # run needs at its end.
    SPARE = 40

    def initialize(allowance, tagged, files)
      @allowance = allowance
      @tagged = tagged
      @needed = files + RELEASE + RECORD
    end

    def check
      # A tag whose release can't follow it would use the version number up, so
      # the job stops before it, and the build cop runs it again.
      raise GitHub::Limited, said unless @allowance.covers?(@needed + SPARE)
    end

    private

    def said
      "GitHub allows this repository's runs #{@allowance}, too few to release #{@tagged.tag} from #{@tagged.short} " \
        "beside this run's other releases and your other workflows"
    end
  end
end
