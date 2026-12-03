# frozen_string_literal: true

require_relative "error"
require_relative "../issues/marker"
require_relative "../issues/open_issue"

module Cutter
  module GitHub
    class ListedIssue
      # GitHub names the run's token as the author of what it creates.
      AUTHOR = "github-actions[bot]"
      NUMBERLESS = "GitHub's answer holds an issue whose number is no positive integer"

      def initialize(json)
        @json = json
      end

      def ours?
        # GitHub lists a pull request among the issues, and anyone with push
        # access can put the label on an issue of theirs.
        !@json.key?("pull_request") && @json.dig("user", "login") == AUTHOR && Issues::Marker::FORM.match?(body)
      end

      def open = Issues::OpenIssue.new(number:, url: @json.fetch("html_url"), body:)

      private

      def body = @json["body"].to_s

      def number
        # The number goes into the path of a later request, so only a number
        # of an issue can, and GitHub's answer stays out of the message.
        @json.fetch("number").then { it.is_a?(Integer) && it.positive? ? it : raise(Error, NUMBERLESS) }
      end
    end
  end
end
