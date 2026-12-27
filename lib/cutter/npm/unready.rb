# frozen_string_literal: true

require_relative "problem"

module Cutter
  module Npm
    class Unready
      NODELESS = "Node.js, which npm runs on, could not be downloaded"

      def initialize(text)
        @text = text
      end

      def problems(_packages, _version) = Problem.all([@text])
    end
  end
end
