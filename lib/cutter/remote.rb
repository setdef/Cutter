# frozen_string_literal: true

require_relative "push_answer"

module Cutter
  class Remote
    def initialize(url:, branch:, credentials:)
      @url = url
      @ref = "refs/heads/#{branch}"
      @credentials = credentials
    end

    def fetch(git) = @credentials.with { git.run(["fetch", "-q", "--depth=1", "--no-tags", @url, @ref], config: it) }

    def push(git)
      out, pushed = @credentials.with { git.try(["push", "--porcelain", @url, "HEAD:#{@ref}"], config: it) }
      PushAnswer.new(out, pushed)
    end
  end
end
