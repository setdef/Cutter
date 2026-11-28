# frozen_string_literal: true

require_relative "git"
require_relative "push_answer"

module Cutter
  class Remote
    # git gives up on a transfer that runs slower than 1,000 bytes a second
    # for 60 seconds, so that no fetch or push waits in silence forever.
    LIMIT = %w[-c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60].freeze

    def initialize(url:, branch:, credentials:, log:)
      @url = url
      @branch = branch
      @credentials = credentials
      @log = log
    end

    # @dynamic branch
    attr_reader :branch

    def fetch(git)
      @log.puts "Cutter: git fetch #{@url} #{ref}"
      @credentials.with { git.run(["fetch", "-q", "--depth=1", "--no-tags", @url, ref], config: LIMIT + it) }
    end

    def push(git)
      target = "HEAD:#{ref}"
      @log.puts "Cutter: git push #{@url} #{target}"
      out, pushed = @credentials.with { git.try(["push", "--porcelain", @url, target], config: LIMIT + it) }
      PushAnswer.new(out, pushed, @branch)
    end

    private

    def ref = "refs/heads/#{@branch}"
  end
end
