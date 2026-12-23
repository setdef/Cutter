# frozen_string_literal: true

require_relative "git_history"
require_relative "logged_changelog"

class DatedChangelogCheck
  def initialize(directory)
    @logged = LoggedChangelog.new(GitHistory.new(directory))
  end

  def problems = @logged.commits.filter_map(&:problem)
end
