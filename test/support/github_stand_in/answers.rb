# frozen_string_literal: true

require "support/github_stand_in/exchange"

class GitHubStandIn
  class Answers
    def initialize
      # The stand-in's canned answers, by request line.
      @answers = {}
    end

    def []=(line, answer)
      @answers[line] = answer
    end

    def fetch(line) = @answers.fetch(line)

    def for(request)
      line = request.line
      # A line that ends with `?` answers any query on its path, for a request
      # whose query a test can't know, such as one with the time it was made.
      @answers.fetch(line) { @answers.fetch(line.sub(/\?.*\z/, "?"), NOT_FOUND) }
    end
  end
end
