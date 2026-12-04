# frozen_string_literal: true

require "json"
require_relative "input_value"
require_relative "refusal"

module Cutter
  module CommandLine
    class CallerInput
      # The release and version workflows' inputs, which Cutter reads all
      # from .config/cutter.yml or all from the inputs. The build cop's
      # three are the other such group.
      RELEASE = %w[changelog packages record-command title release-without-tag].freeze

      def self.agreed(inputs) = inputs.fetch(0).agreed(inputs)

      def initialize(call, key, value)
        @call = call
        @key = key
        @value = InputValue.of(key, value)
      end

      # @dynamic key
      attr_reader :key

      def release? = RELEASE.include?(@key)

      def group = release? ? "the release settings" : "the build cop's settings"

      def file = @call.file

      def job = @call.job

      def place = @call.place

      def reason = @value.reason

      def setting = @value.setting

      def given = "#{place} gives #{@key}"

      def blocking
        "#{given}, and #{reason}, and Cutter reads #{group} all from the file or all from the inputs, so the project " \
          "stays on its inputs"
      end

      def named = reason&.then { "#{@key} (#{it})" } || @key

      def agreed(inputs)
        other = inputs.find { it.setting != setting }
        other ? raise(Refusal, against(other)) : setting
      end

      def to_h = { file:, job:, input: @key, reason: }

      private

      def against(other)
        "#{given} #{JSON.generate(setting)}, and #{other.place} gives #{JSON.generate(other.setting)}; give both one " \
          "value, and run cutter init again"
      end
    end
  end
end
