# frozen_string_literal: true

require "simplecov"

SimpleCov.start do
  deprecations :raise
  # A run's coverage stands alone: merged results from an earlier run, even of
  # one file or of an older version of the code, skewed the percentages.
  merging false
  enable_coverage :branch
  remove_filter %r{\A(test|features|spec|autotest)/}
  cover "{lib,tasks,test/support}/**/*.rb"
  coverage(:line) { minimum 100, per: :file }
  coverage(:branch) { minimum 100, per: :file }
end

require "minitest/autorun"
require "minitest/error_on_warning"
require "support/git_isolation"
require "support/network_guard"
