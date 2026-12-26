# frozen_string_literal: true

require "bundler"
require "etc"
require "minitest/test_task"
require "rubocop/rake_task"
require_relative "tasks/dated_changelog_check"
require_relative "tasks/doc_coverage"
require_relative "tasks/doc_placement"
require_relative "tasks/lockfile_check"
require_relative "tasks/project_ruby_files"
require_relative "tasks/ruby_critic_report"

namespace :bundle do
  desc "Fail unless Gemfile.lock satisfies the Gemfile and matches git's staged copy"
  task :frozen do
    Bundler.with_original_env do
      sh({ "BUNDLE_FROZEN" => "true" }, "bundle", "install", "--quiet")
    end
    problem = LockfileCheck.new(Dir.pwd).problem
    abort problem if problem
  end
end

namespace :changelog do
  desc "Fail when a commit, or an edit not yet committed, changes a dated section of CHANGELOG.md"
  task :dated do
    problems = DatedChangelogCheck.new(Dir.pwd).problems
    abort problems.join("\n") unless problems.empty?
  end
end

Minitest::TestTask.create do |t|
  t.test_globs = ["test/suite.rb"]
end

RuboCop::RakeTask.new

# The strict preset leaves some diagnostics at hint level, such as a method
# sig/ declares that lib/ doesn't define; reporting from hint up fails on all.
desc "Type-check the Ruby against sig/ with Steep's strict diagnostics"
task :steep do
  sh "steep", "check", "--severity-level=hint", "--jobs=#{Etc.nprocessors}"
end

desc "Fail unless every Ruby file rates A in RubyCritic and has no smells"
task :rubycritic do
  problems = RubyCriticReport.new(FileList["**/*.rb"]).problems
  abort problems.join("\n") unless problems.empty?
end

desc "Check every file's copyright and license against the REUSE Specification"
task :reuse do
  sh "reuse", "lint", "--lines"
end

namespace :rdoc do
  desc "Fail unless every declaration in sig/ has a doc comment"
  task :coverage do
    abort "RDoc coverage is incomplete." unless DocCoverage.new(FileList["sig/**/*.rbs"]).complete?
  end
end

namespace :docs do
  desc "Fail on a comment directly above a def, class, or module in any Ruby file git tracks or doesn't ignore"
  task :placement do
    misplaced = ProjectRubyFiles.new(Dir.pwd).paths.flat_map { |path| DocPlacement.new(path).misplaced }
    abort misplaced.join("\n") unless misplaced.empty?
  end
end

desc "Lint every workflow in .github/workflows with actionlint"
task :actionlint do
  sh "actionlint"
end

namespace :cutter do
  desc "Fail on a problem cutter lint finds in this project's settings and changelog"
  task :lint do
    ruby "exe/cutter", "lint"
  end
end

CHECKS = %w[bundle:frozen changelog:dated cutter:lint test rubocop steep rubycritic reuse rdoc:coverage docs:placement
            actionlint].freeze

desc "Run every quality gate, except those PROVEN_CHECKS lists"
task :default do
  (CHECKS - ENV.fetch("PROVEN_CHECKS", "").split).each do |check|
    Rake::Task[check].invoke
  rescue StandardError, SystemExit
    # GitHub shows a line that starts so on the run's page.
    warn "#{'::error::' if ENV['GITHUB_ACTIONS']}#{check} failed. To run it alone: bundle exec rake #{check}"
    raise
  end
end
