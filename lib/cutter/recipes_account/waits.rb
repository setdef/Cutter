# frozen_string_literal: true

module Cutter
  module RecipesAccount
    module Waits
      def self.of(environment)
        # The request that changes an environment takes these back, since
        # GitHub's docs don't say that it keeps what it leaves out.
        rules = environment.to_h["protection_rules"].to_a
        rules.flat_map { read(it).to_a }.to_h
      end

      def self.read(rule)
        case rule.fetch("type")
        when "wait_timer" then { wait_timer: rule.fetch("wait_timer") }
        when "required_reviewers" then reviews(rule)
        else {}
        end
      end

      def self.reviews(rule)
        reviewers = rule.fetch("reviewers").map { { type: it.fetch("type"), id: it.fetch("reviewer").fetch("id") } }
        { prevent_self_review: rule.fetch("prevent_self_review", false), reviewers: }
      end
    end
  end
end
