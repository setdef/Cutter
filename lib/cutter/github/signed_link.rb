# frozen_string_literal: true

require "net/http"
require "uri"
require_relative "exchange"
require_relative "response"

module Cutter
  module GitHub
    class SignedLink
      def initialize(location)
        @link = URI(location)
      end

      def bytes(timeouts, log)
        # The signature in the link's query lets anyone with the link read the
        # file, so the request carries no token, and the log and any message
        # show the link without its query.
        exchange = Exchange.new(Net::HTTP::Get.new(@link, "User-Agent" => "Cutter"), timeouts, log, shown: to_s)
        answer = exchange.answer
        Response.new(exchange.target, answer).check
        answer.body
      end

      def to_s = "GET #{@link.scheme}://#{@link.host}:#{@link.port}#{@link.path}"
    end
  end
end
