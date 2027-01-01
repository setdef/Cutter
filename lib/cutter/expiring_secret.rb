# frozen_string_literal: true

require_relative "concealed"

module Cutter
  class ExpiringSecret
    include Concealed

    # @dynamic value
    attr_reader :value

    def initialize(value, expires_at)
      @value = value
      @expires_at = expires_at
    end

    def outlasts?(time) = @expires_at > time
  end
end
