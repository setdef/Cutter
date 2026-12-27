# frozen_string_literal: true

require_relative "../fetch_answer"
require_relative "../push_answer"
require_relative "change"
require_relative "deploy_key"

module Cutter
  module Recipes
    class Update
      def initialize(shelf, key, release, report)
        @checkout = shelf.checkout
        @key = key
        @choice = -> { Change.new(shelf, release) }
        @report = report
      end

      def result
        FetchAnswer.guarding(@checkout.branch) { @checkout.fetch }
        change = @choice.call
        change.needed? ? checked(change) : @report.unchanged(change.found)
      end

      private

      def checked(change)
        faults = change.faults
        faults.empty? ? pushed(change) : faults
      end

      def pushed(change)
        change.commit(@checkout)
        answer = @checkout.push_with(@key)
        answer.raced? ? PushAnswer::RACED : told(change, answer.unpushed("", DeployKey::REFUSED))
      end

      def told(change, refused) = refused ? [refused] : @report.published(change.recipes)
    end
  end
end
