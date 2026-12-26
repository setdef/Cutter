# frozen_string_literal: true

require_relative "release_concerns"

module Cutter
  class TagDelivery
    def initialize(step, desk, err)
      @step = step
      @desk = desk
      @err = err
    end

    def of(candidate, github, &)
      return publish(candidate, github, &) unless candidate.published?

      publication = candidate.publication
      publication.finished? ? finished(publication, candidate.tagged.tag) : unfinished(candidate)
    end

    private

    def publish(candidate, github)
      candidate.publish(github, @err)
      candidate.announce(@step)
      yield candidate
      # A release went out, so a run for a branch needs no App for one.
      @desk.settle([], [ReleaseConcerns::APP], 0)
    end

    def finished(publication, tag)
      # A run for a tag whose release a run for a branch published, or a
      # rerun of a run that finished its work, has nothing left to do, which
      # is no failure.
      @step.pass(publication.done)
      @desk.settle([], [ReleaseConcerns.key(tag)], 0)
    end

    def unfinished(candidate)
      candidate.go_on(@step)
      0
    end
  end
end
