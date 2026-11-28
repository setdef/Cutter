# frozen_string_literal: true

require "bundler"
require "minitest/test_task"
require "rubocop/rake_task"

namespace :bundle do
  desc "Fail unless Gemfile.lock already satisfies the Gemfile"
  task :frozen do
    Bundler.with_original_env do
      sh({ "BUNDLE_FROZEN" => "true" }, "bundle", "install", "--quiet")
    end
  end
end

Minitest::TestTask.create do |t|
  t.test_globs = ["test/**/*_test.rb"]
end

RuboCop::RakeTask.new

desc "Run every quality gate"
task default: %w[bundle:frozen test rubocop]
