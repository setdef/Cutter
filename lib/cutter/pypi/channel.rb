# frozen_string_literal: true

require_relative "wheel"

module Cutter
  module PyPI
    module Channel
      def self.to_s = "PyPI"

      def self.file(path) = Wheel.new(path)

      def self.unknown(project) = "PyPI doesn't have #{project} yet. Before the release, run `cutter connect pypi`."
    end
  end
end
