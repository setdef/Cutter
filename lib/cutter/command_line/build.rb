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

      def pin(trace)
        # GitHub lets nobody move the tag of one of Cutter's releases. A build
        # that is no release has only its commit to pin.
        tag = "v#{@version}"
        Tag.new(tag).version ? Pin.new(tag) : Pin.new(@commit || TracedGit.new(@folder, trace).own_head, @version)
      end
    end
  end
end
