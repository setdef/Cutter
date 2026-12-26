# frozen_string_literal: true

require_relative "git"
require_relative "push_answer"

module Cutter
  class Remote
    # git gives up on a transfer that runs slower than 1,000 bytes a second
    # for 60 seconds, so that no fetch or push waits in silence forever.
    LIMIT = %w[-c http.lowSpeedLimit=1000 -c http.lowSpeedTime=60].freeze

    def initialize(url:, reach:, credentials:, log:)
      @url = url
      @reach = reach
      @credentials = credentials
      @log = log
    end

    def branch = @reach.branch

    def fetch(git, *commits, depth: 1)
      refs = [@reach.ref, *commits]
      @log.puts "Cutter: git fetch #{@url} #{refs.join(' ')}"
      @credentials.with { git.run(["fetch", "-q", "--depth=#{depth}", "--no-tags", @url, *refs], config: LIMIT + it) }
    end

    def fetch_since(git, tag, *commits)
      @log.puts "Cutter: git fetch #{@url} #{commits.join(' ')}, since #{tag}"
      since = "--shallow-exclude=refs/tags/#{tag}"
      @credentials.with { git.run(["fetch", "-q", "--no-tags", since, @url, *commits], config: LIMIT + it) }
    end

    def fetch_lacking(git, released)
      held = @reach.ref
      @log.puts "Cutter: git fetch #{@url} #{released}, leaving out what #{held} holds"
      exclude = "--shallow-exclude=#{held}"
      @credentials.with { git.run(["fetch", "-q", "--no-tags", exclude, @url, released], config: LIMIT + it) }
    end

    def deepen(git, released)
      @log.puts "Cutter: git fetch #{@url} #{released}, one commit deeper"
      @credentials.with { git.run(["fetch", "-q", "--no-tags", "--deepen=1", @url, released], config: LIMIT + it) }
    end

    def push(git, credentials = @credentials)
      target = "HEAD:refs/heads/#{branch}"
      @log.puts "Cutter: git push #{@url} #{target}"
      out, pushed, err = credentials.with { git.try(["push", "--porcelain", @url, target], config: LIMIT + it) }
      PushAnswer.new(out, pushed, branch, err)
    end
  end
end
