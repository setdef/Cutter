# frozen_string_literal: true

require_relative "../concealed"
require_relative "host"

module Cutter
  module RubyGems
    class Owner
      include Concealed

      def initialize(api, key)
        @api = api
        @key = key
      end

      def push(bytes) = Host.new(@api).push(@key, bytes)

      def trust(gem, publisher)
        path = "api/v1/gems/#{gem}/trusted_publishers"
        return if publisher.listed?(@api.get(path, headers).granted.json)

        @api.post(path, publisher.form, headers).granted
      end

      private

      def headers = { "Authorization" => @key, "Accept" => "application/json" }
    end
  end
end
