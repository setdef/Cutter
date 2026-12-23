# frozen_string_literal: true

require_relative "changelog_commit"

class LoggedChangelog
  def initialize(history)
    @history = history
  end

  def commits
    # A commit that origin's trunk has was checked before it landed, so the
    # commits to check are those it lacks, or the tip when it lacks none.
    ahead = @history.ahead
    (ahead.empty? ? ["HEAD"] : ahead).map { commit(it) }
  end

  private

  def commit(revision)
    logged = LoggedCommit.read(@history, revision)
    ChangelogCommit.new(@history, logged, @history.file_at(logged.sha, ChangelogCommit::PATH))
  end
end
