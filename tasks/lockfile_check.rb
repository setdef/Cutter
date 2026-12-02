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
    changed, error, status = Open3.capture3("git", "-C", @directory, "diff", "--name-only", "--", "Gemfile.lock")
    # No output would pass a lockfile that git never compared.
    raise "git diff failed in #{@directory}: #{error}" unless status.success?

    MESSAGE unless changed.empty?
  end
end
