# frozen_string_literal: true

require "open3"

class LockfileCheck
  MESSAGE = "Gemfile.lock differs from the copy in git's index: run `bundle install` and stage Gemfile.lock"

  def initialize(directory)
    @directory = directory
  end

  def problem
    # `bundle exec` rewrites Gemfile.lock to match the Gemfile before the
    # Rakefile loads, so only a comparison with git's copy can show the rewrite.
    changed, = Open3.capture2("git", "-C", @directory, "diff", "--name-only", "--", "Gemfile.lock")
    MESSAGE unless changed.empty?
  end
end
