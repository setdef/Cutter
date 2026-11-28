# frozen_string_literal: true

require "bundler"
require "etc"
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

# The strict preset leaves some diagnostics at hint level, such as a method
# sig/ declares that lib/ doesn't define; reporting from hint up fails on all.
desc "Type-check the Ruby against sig/ with Steep's strict diagnostics"
task :steep do
  sh "steep", "check", "--severity-level=hint", "--jobs=#{Etc.nprocessors}"
end

desc "Check every file's copyright and license against the REUSE Specification"
task :reuse do
  sh "reuse", "lint", "--lines"
end

desc "Run every quality gate"
task default: %w[bundle:frozen test rubocop steep reuse]
