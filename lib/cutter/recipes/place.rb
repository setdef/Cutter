# frozen_string_literal: true

require_relative "../commit_tries"
require_relative "../fetch_answer"
require_relative "rehearsal"
require_relative "report"
require_relative "update"

module Cutter
  module Recipes
    class Place
      def initialize(channel, repository, shelves, key)
        @channel = channel
        @repository = repository
        @shelves = shelves
        @key = key
      end

      # @dynamic repository
      attr_reader :repository

      def to_s = "#{@channel}, in #{@repository}"

      def take(release, step)
        shelf = @shelves.shelf(@repository, release.repository)
        problems = CommitTries.new(Update.new(shelf, @key, release, Report.new(step, self, release))).result
        problems.is_a?(Symbol) ? ["#{@repository} moved under every try to push to it"] : problems
      end

      def previewed(release)
        shelf = @shelves.shelf(@repository, release.repository)
        checkout = shelf.checkout
        FetchAnswer.guarding(checkout.branch) { checkout.fetch }
        Rehearsal.new(shelf, release, self).lines
      end
    end
  end
end
