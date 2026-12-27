# frozen_string_literal: true

module Cutter
  module PyPI
    class Unready
      UVLESS = "uv, which uploads the wheels, could not be downloaded"

      def initialize(text)
        @text = text
      end

      def problems(_wheels, _version) = [@text]
    end
  end
end
