# frozen_string_literal: true

# Minitest::TestTask puts a require for each file its globs match on one command
# line, and Windows ends a command line at 32,767 characters, so the Rakefile
# gives it this file alone.
Dir.glob("**/*_test.rb", base: __dir__).sort.shuffle.each { require_relative it }
