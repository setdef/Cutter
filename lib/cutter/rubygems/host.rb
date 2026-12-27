# frozen_string_literal: true

require "json"
require "net/http"
require_relative "../site"
require_relative "key_answer"
require_relative "push_answer"

module Cutter
  module RubyGems
    class Host
      TIMEOUTS = { open_timeout: 10, read_timeout: 120, write_timeout: 120 }.freeze
      EXCHANGE = "api/v1/oidc/trusted_publisher/exchange_token"
      PUSH = "api/v1/gems"

      def initialize(url, log, timeouts: TIMEOUTS)
        @site = Site.new(url, log, timeouts)
      end

      def key(id_token)
        request = post(EXCHANGE, "Content-Type" => "application/json", "Accept" => "application/json")
        request.body = JSON.generate(jwt: id_token)
        KeyAnswer.new(request, @site.answer(request)).key
      end

      def push(key, bytes)
        request = post(PUSH, "Authorization" => key, "Content-Type" => "application/octet-stream")
        request.body = bytes
        PushAnswer.new(request, @site.answer(request))
      end

      private

      def post(path, headers) = Net::HTTP::Post.new(@site.link(path), headers)
    end
  end
end
