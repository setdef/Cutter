# frozen_string_literal: true

require "json"
require_relative "key_answer"
require_relative "push_answer"

module Cutter
  module RubyGems
    class Host
      EXCHANGE = "api/v1/oidc/trusted_publisher/exchange_token"
      PUSH = "api/v1/gems"

      def initialize(api)
        @api = api
      end

      def key(id_token)
        headers = { "Content-Type" => "application/json", "Accept" => "application/json" }
        KeyAnswer.new(@api.post(EXCHANGE, JSON.generate(jwt: id_token), headers)).key
      end

      def push(key, bytes)
        headers = { "Authorization" => key, "Content-Type" => "application/octet-stream" }
        PushAnswer.new(@api.post(PUSH, bytes, headers))
      end
    end
  end
end
