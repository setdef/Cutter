# frozen_string_literal: true

require_relative "stable_concerns"

module Cutter
  class StableReport
    def initialize(step, tally, name)
      @step = step
      @tally = tally
      @name = name
    end

    def there(summary)
      @tally.gone(StableConcerns::KEY)
      done(summary)
    end

    def failed(error)
      message = "#{error}; to move #{@name}, run this release job again, or wait for the next release"
      # GitHub answers a request it refuses for the setup with a 4xx, which
      # every later run gets too; a 5xx or no answer, a later run may not.
      error.repeats? ? left(message) : stop(message)
    end

    def left(message) = waiting(StableConcerns.behind(@name, message), message)

    private

    def waiting(concern, message)
      @tally.left(concern)
      stop(message)
    end

    def done(summary)
      @step.summarize(summary)
      0
    end

    def stop(message)
      # The release is published and recorded, and the job run again or the
      # next release moves stable, so the warning says what is left, and no
      # run fails.
      @step.warning(message)
      done(message)
    end
  end
end
