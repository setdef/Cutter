# frozen_string_literal: true

require "minitest"
require "tmpdir"

module GitIsolation
  NAMES = %w[GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM GIT_ALLOW_PROTOCOL].freeze

  def self.within(&)
    saved = values
    Dir.mktmpdir do |folder|
      # Without this, git run by a test, directly or through Cutter::Git, would
      # ask the credential helpers and read the settings of whichever machine
      # runs the tests. A test that needs a global setting writes it in a file
      # of its own, and points GIT_CONFIG_GLOBAL at it for the git it runs.
      # GIT_ALLOW_PROTOCOL makes git refuse every remote but a folder, since
      # NetworkGuard covers this process and not the git it starts, and an
      # environment variable, unlike a setting, can't be replaced by a test's
      # own config file.
      set(NAMES.zip([empty_config(folder), "1", "file"]))
      yield
    end
  ensure
    set(NAMES.zip(saved))
  end

  def self.leave_hook_repository
    # Git gives a hook variables such as GIT_DIR and GIT_INDEX_FILE, and a git
    # command that has them works on the hook's repository from any folder. So
    # when a hook runs the suite, a test's scratch repository is the real one.
    # No test has a use for them, so they are removed for good, before any test
    # runs. Git lists them itself.
    IO.popen(%w[git rev-parse --local-env-vars], &:read).split.each { ENV.delete(it) }
  end

  def self.values = ENV.values_at(*NAMES)

  def self.empty_config(folder) = File.join(folder, "gitconfig").tap { File.write(it, "") }

  def self.set(pairs) = pairs.each { |name, value| ENV[name] = value }

  module Run
    def run(...)
      # Making a test's instance runs inside the isolation too, since a test
      # case may run git when it is made.
      GitIsolation.within { super }
    end
  end

  leave_hook_repository
  Minitest::Runnable.singleton_class.prepend(Run)
end
