# frozen_string_literal: true

require "support/fake_github"

# A FakeGitHub that has no token, so that it can answer nothing.
class TokenlessGitHub < FakeGitHub
  def problem = "GitHub says no"
end
