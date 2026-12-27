# frozen_string_literal: true

require "json"
require "net/http"
require_relative "../site"
require_relative "refusal"

module Cutter
  module PyPI
    class Answer
      def initialize(request, answer)
        @request = request
        @answer = answer
      end

      def missing? = @answer.is_a?(Net::HTTPNotFound)

      def object
        found = document if @answer.is_a?(Net::HTTPSuccess)
        found || raise(refusal)
      end

      def refusal
        # The rest of the answer may quote the token that was sent.
        code = document.to_h.fetch("errors", []).first.to_h["code"]
        Refusal.new(["PyPI answered #{@answer.code} to #{Site.asked(@request)}", *code].join(": "))
      end

      private

      def document
        Hash.try_convert(JSON.parse(@answer.body.to_s))
      rescue JSON::ParserError
        nil
      end
    end
  end
end
