# frozen_string_literal: true

require_relative "changelog_commit"
require_relative "git_history"

class DatedChangelogCheck
  def initialize(directory)
    @history = GitHistory.new(directory)
  end

  def problems
    # A commit that origin's trunk has was checked before it landed, so the
    # commits to check are those it lacks, or the tip when it lacks none.
    ahead = @history.ahead
    (ahead.empty? ? ["HEAD"] : ahead).filter_map { ChangelogCommit.new(@history, it).problem }
  end
end
