# frozen_string_literal: true

require "net/http"
require_relative "exchange"
require_relative "response"
require_relative "signed_link"

module Cutter
  module GitHub
    class Download
      def initialize(request, timeouts, log)
        @request = request
        @timeouts = timeouts
        @log = log
      end

      def bytes
        exchange = Exchange.new(@request, @timeouts, @log)
        answer = exchange.answer
        # GitHub sends a release's file from another host, at a link signed
        # for a few minutes.
        return SignedLink.new(answer["location"].to_s).bytes(@timeouts, @log) if answer.is_a?(Net::HTTPRedirection)

        Response.new(exchange.target, answer).check
        answer.body
      end
    end
  end
end
