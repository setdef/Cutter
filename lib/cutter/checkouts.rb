# frozen_string_literal: true

require_relative "checkout"
require_relative "git"
require_relative "reached_branch"
require_relative "remote"

module Cutter
  class Checkouts
    def initialize(url:, folder:, credentials:, log:)
      @url = url
      @folder = folder
      @credentials = credentials
      @log = log
    end

    def call(branch)
      # Every branch is checked out in the one folder: the records are made
      # one after another, and each fetch leaves the folder holding that
      # branch's tip and nothing else.
      remote = Remote.new(url: @url, reach: ReachedBranch.new(branch), credentials: @credentials, log: @log)
      Checkout.new(Git.new(@folder, @log), @folder, remote)
    end
  end
end
