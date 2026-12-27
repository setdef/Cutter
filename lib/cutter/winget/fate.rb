# frozen_string_literal: true

require "time"

module Cutter
  module WinGet
    class Fate
      # The label of a request that Microsoft's bot closes when nobody answers.
      UNANSWERED = "No-Recent-Activity"

      def initialize(pull, labels)
        @open = pull["state"] == "open"
        @merged = pull["merged_at"]
        @closed = pull["closed_at"]
        @labels = labels
      end

      def merged? = @merged ? true : false

      def closed = Time.iso8601(@closed.to_s)

      def open? = @open

      def lapsed_since?(time) = @labels.include?(UNANSWERED) && !@open && !merged? && closed > time
    end
  end
end
