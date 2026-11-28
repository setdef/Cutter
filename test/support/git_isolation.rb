# frozen_string_literal: true

require "minitest"
require "tmpdir"

# Runs each test with a git that reads no configuration but the test's own:
# the global one is an empty file in a temporary folder of the test's, and
# the system one is not read. Without it, git run by a test, directly or
# through Cutter::Git, would ask the credential helpers and read the
# settings of whichever machine runs the tests. A test that needs a global
# setting writes it in a file of its own, and points GIT_CONFIG_GLOBAL at it
# for the git it runs.
#
# The isolation covers making the test's instance as well as running the
# test, since a test case may run git when it is made, and the variables
# return to what they were afterward.
module GitIsolation
  NAMES = %w[GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM].freeze

  def self.within(&)
    saved = values
    Dir.mktmpdir do |folder|
      set(NAMES.zip([empty_config(folder), "1"]))
      yield
    end
  ensure
    set(NAMES.zip(saved))
  end

  # Returns the variables' values now, in the order of NAMES.
  def self.values = ENV.values_at(*NAMES)

  def self.empty_config(folder) = File.join(folder, "gitconfig").tap { File.write(it, "") }

  def self.set(pairs) = pairs.each { |name, value| ENV[name] = value }

  # Wraps the making and running of each test method of a test case.
  module Run
    def run(...) = GitIsolation.within { super }
  end

  Minitest::Runnable.singleton_class.prepend(Run)
end
