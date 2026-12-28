# frozen_string_literal: true

require "support/fake_github"

class TokenlessGitHub < FakeGitHub
  def problem = "GitHub says no"
end
