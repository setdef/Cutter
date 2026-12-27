# frozen_string_literal: true

require "json"
require "net/http"
require_relative "refusal"

module Cutter
  module Npm
    class Answer
      # What npm answers to ask for another try, which says nothing of a
      # package's setup.
      AGAIN = %w[408 429].freeze

      def self.parsed(text)
        found = JSON.parse(text)
        found if found.is_a?(Hash)
      rescue JSON::ParserError
        # The reader's error quotes what it couldn't read, which may be a
        # token.
        nil
      end

      def initialize(request, answer)
        @request = request
        @answer = answer
      end

      def document = @answer.is_a?(Net::HTTPNotFound) ? {} : object

      def token
        return if refused?

        found = object["token"]
        found.is_a?(String) ? found : raise(refusal)
      end

      private

      def refused? = @answer.is_a?(Net::HTTPClientError) && !AGAIN.include?(@answer.code)

      def object = (Answer.parsed(@answer.body.to_s) if @answer.is_a?(Net::HTTPSuccess)) || raise(refusal)

      def refusal = Refusal.new("npm answered #{@answer.code} to #{@request.method} #{@request.path}")
    end
  end
end
