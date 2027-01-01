# frozen_string_literal: true

require "time"
require_relative "../concealed"

module Cutter
  module GitHub
    class InstallationToken
      include Concealed

      def self.read(answer) = new(answer.fetch("token"), Time.iso8601(answer.fetch("expires_at")))

      # @dynamic value
      attr_reader :value

      def initialize(value, expires_at)
        @value = value
        @expires_at = expires_at
      end

      def outlasts?(time) = @expires_at > time
    end
  end
end
