# frozen_string_literal: true

require "net/http"
require "uri"
require_relative "../github/exchange"
require_relative "reply"

module Cutter
  module RubyGems
    class Api
      TIMEOUTS = { open_timeout: 10, read_timeout: 120, write_timeout: 120 }.freeze

      def initialize(url, log, timeouts: TIMEOUTS)
        @base = URI("#{url.chomp('/')}/")
        @log = log
        @timeouts = timeouts
      end

      def get(path, headers = {}) = reply(Net::HTTP::Get.new(uri(path), headers))

      def post(path, body, headers)
        request = Net::HTTP::Post.new(uri(path), headers)
        request.body = body
        reply(request)
      end

      private

      def uri(path) = URI.join(@base, path)

      def reply(request)
        request["User-Agent"] = "Cutter"
        exchange = GitHub::Exchange.new(request, @timeouts, @log)
        Reply.new(exchange.target, exchange.answer)
      end
    end
  end
end
