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

    def fetch(git, *commits, depth: 1)
      refs = [ref, *commits]
      @log.puts "Cutter: git fetch #{@url} #{refs.join(' ')}"
      @credentials.with { git.run(["fetch", "-q", "--depth=#{depth}", "--no-tags", @url, *refs], config: LIMIT + it) }
    end

    def fetch_lacking(git, released)
      @log.puts "Cutter: git fetch #{@url} #{released}, leaving out what #{@branch} holds"
      exclude = "--shallow-exclude=#{ref}"
      @credentials.with { git.run(["fetch", "-q", "--no-tags", exclude, @url, released], config: LIMIT + it) }
    end

    def deepen(git, released)
      @log.puts "Cutter: git fetch #{@url} #{released}, one commit deeper"
      @credentials.with { git.run(["fetch", "-q", "--no-tags", "--deepen=1", @url, released], config: LIMIT + it) }
    end

    def push(git, credentials = @credentials)
      target = "HEAD:#{ref}"
      @log.puts "Cutter: git push #{@url} #{target}"
      out, pushed, err = credentials.with { git.try(["push", "--porcelain", @url, target], config: LIMIT + it) }
      PushAnswer.new(out, pushed, @branch, err)
    end

    private

    def ref = "refs/heads/#{@branch}"
  end
end
