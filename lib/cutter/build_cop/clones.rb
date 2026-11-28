# frozen_string_literal: true

require "tmpdir"
require_relative "clone"
require_relative "../checkouts"
require_relative "../git"

module Cutter
  module BuildCop
    class Clones
      def initialize(folder, url:, credentials:, log:)
        @folder = folder
        @url = url
        @credentials = credentials
        @log = log
      end

      def of(branch)
        # Each branch's clone has a folder of its own, since a run may hold
        # the revert of one branch while it reverts another.
        folder = Dir.mktmpdir("clone", @folder)
        checkout = Checkouts.new(url: @url, folder:, credentials: @credentials, log: @log).call(branch)
        Clone.new(checkout, Git.new(folder, @log))
      end
    end
  end
end
