# frozen_string_literal: true

require "support/github_stand_in"

class RubyGemsStandIn < GitHubStandIn
  def says(line, status, text)
    # RubyGems.org answers a push with a line of plain text.
    give(line, Answer.new(status, text, { "Content-Type" => "text/plain" }))
  end
end
