# frozen_string_literal: true

require_relative "git_history"
require_relative "logged_changelog"
require_relative "pending_changelog"

class DatedChangelogCheck
  def initialize(directory)
    history = GitHistory.new(directory)
    @logged = LoggedChangelog.new(history)
    @pending = PendingChangelog.new(history, directory)
  end

  def problems = (@logged.commits + @pending.commits).filter_map(&:problem)
end
