# frozen_string_literal: true

require "English"
require_relative "git"
require_relative "push_answer"
require_relative "record_again"

module Cutter
  class Remote
    # git gives up on a transfer that runs slower than 1,000 bytes a second
    # for 60 seconds, so that no fetch or push waits in silence forever.
    LIMIT = %w[-c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60].freeze

    def initialize(url:, branch:, credentials:, log:)
      @url = url
      @ref = "refs/heads/#{branch}"
      @credentials = credentials
      @log = log
    end

    def fetch(git)
      @log.puts "Cutter: git fetch #{@url} #{@ref}"
      @credentials.with { git.run(["fetch", "-q", "--depth=1", "--no-tags", @url, @ref], config: LIMIT + it) }
    rescue GitFailure
      raise GitFailure, RecordAgain.to($ERROR_INFO.to_s)
    end

    def push(git)
      @log.puts "Cutter: git push #{@url} HEAD:#{@ref}"
      out, pushed = @credentials.with { git.try(["push", "--porcelain", @url, "HEAD:#{@ref}"], config: LIMIT + it) }
      PushAnswer.new(out, pushed)
    end
  end
end
