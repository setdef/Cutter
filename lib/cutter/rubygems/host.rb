# frozen_string_literal: true

require "json"
require "net/http"
require "uri"
require_relative "../github/exchange"
require_relative "push_answer"
require_relative "refusal"

module Cutter
  module RubyGems
    class Host
      TIMEOUTS = { open_timeout: 10, read_timeout: 120, write_timeout: 120 }.freeze
      EXCHANGE = "api/v1/oidc/trusted_publisher/exchange_token"
      PUSH = "api/v1/gems"

      def initialize(url, log, timeouts: TIMEOUTS)
        @base = URI("#{url.chomp('/')}/")
        @log = log
        @timeouts = timeouts
      end

      def key(id_token)
        request = post(EXCHANGE, "Content-Type" => "application/json", "Accept" => "application/json")
        request.body = JSON.generate(jwt: id_token)
        answer = exchange(request)
        # A message may go into an issue, where the runner hides nothing, so
        # it gives the status alone, and none of an answer about the token.
        raise Refusal.answered(request, answer) unless answer.is_a?(Net::HTTPCreated)

        JSON.parse(answer.body).fetch("rubygems_api_key")
      end

      def push(key, bytes)
        request = post(PUSH, "Authorization" => key, "Content-Type" => "application/octet-stream")
        request.body = bytes
        PushAnswer.new(request, exchange(request))
      end

      private

      def post(path, headers) = Net::HTTP::Post.new(URI.join(@base, path), headers.merge("User-Agent" => "Cutter"))

      def exchange(request) = GitHub::Exchange.new(request, @timeouts, @log).answer
    end
  end
end
