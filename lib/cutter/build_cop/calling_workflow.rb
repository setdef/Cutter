# frozen_string_literal: true

require_relative "verbatim"

module Cutter
  module BuildCop
    class CallingWorkflow
      def initialize(env)
        # GitHub gives a called workflow its caller's ref path, as
        # `acme/invoice/.github/workflows/build-cop.yml@refs/heads/trunk`.
        @file = env.fetch("CUTTER_CALLER_WORKFLOW")[/\A[^@]*/].to_s.split("/").last.to_s
        @ref = env.fetch("CUTTER_CALLER_REF")
      end

      def start(github) = github.start_workflow(@file, @ref)

      def to_s = "#{Verbatim.new(@file)} on #{Verbatim.new(@ref)}"
    end
  end
end
