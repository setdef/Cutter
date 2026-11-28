# frozen_string_literal: true

require "simplecov"

SimpleCov.start do
  deprecations :raise
  enable_coverage :branch
  remove_filter %r{\A(test|features|spec|autotest)/}
  cover "{lib,tasks,test/support}/**/*.rb"
  coverage(:line) { minimum 100, per: :file }
  coverage(:branch) { minimum 100, per: :file }
end

require "minitest/autorun"
require "minitest/error_on_warning"
require "support/network_guard"
