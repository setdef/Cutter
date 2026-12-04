# frozen_string_literal: true

require_relative "../tag"
require_relative "dispatch"
require_relative "pin"
require_relative "traced_git"

module Cutter
  module CommandLine
    class Build
      # The root of the checkout of Cutter this code is in, when it is in one.
      CHECKOUT = File.expand_path("../../..", __dir__.to_s)

      def initialize(folder = CHECKOUT, version: Dispatch::VERSION, commit: Dispatch::COMMIT)
        @folder = folder
        @version = version
        @commit = commit
      end

      def pin(trace) = Pin.new(@commit || TracedGit.new(@folder, trace).own_head, label)

      private

      def label = Tag.new(tag).version ? tag : @version

      def tag = "v#{@version}"
    end
  end
end
