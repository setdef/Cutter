# frozen_string_literal: true

require "tmpdir"
require_relative "clone"
require_relative "../checkout"
require_relative "../git"
require_relative "../remote"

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
        folder = Dir.mktmpdir("clone", @folder)
        git = Git.new(folder, @log)
        remote = Remote.new(url: @url, branch:, credentials: @credentials, log: @log)
        Clone.new(Checkout.new(git, folder, remote), git)
      end
    end
  end
end
