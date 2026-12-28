# frozen_string_literal: true

require_relative "series"

module Cutter
  class ProvingRun
    # A look every 15 seconds keeps a whole wait to 61 requests, of the
    # 1,000 an hour GitHub allows a repository's tokens.
    INTERVAL = 15
    # The run that writes a commit of Cutter's is still going when that
    # commit's run starts: the release job pushes the commit, and the jobs
    # after it, such as one that pushes gems, have yet to end.
    LIMIT = 15 * 60

    class Unrun
      def initialize(words)
        @words = words
      end

      def to_s = @words
    end

    def initialize(github, workflow, commit)
      @github = github
      @workflow = workflow
      @commit = commit
    end

    def found(timer)
      # @type var run: SeenRun?
      run = newest
      while run&.going? && !timer.over?
        timer.pause(INTERVAL)
        run = newest
      end
      run ? judged(run) : Unrun.new("#{@workflow} has no run for a push or a dispatch of #{parent}")
    end

    def self.unpassed(jobs, where)
      return "#{where} has no job" if jobs.empty?

      names = jobs.reject(&:green?).map(&:name)
      "#{Series.new(names)} did not pass in #{where}" unless names.empty?
    end

    private

    def newest = @github.runs_of(@workflow, @commit).select(&:of_commit?).max_by(&:id)

    def judged(run)
      where = ran(run)
      return "#{where} was still going after #{LIMIT / 60} minutes" if run.going?

      ProvingRun.unpassed(@github.run_jobs(run.id), where) || run
    end

    def ran(run) = "#{run} of #{@workflow} at #{parent}"

    def parent = "the parent, #{@commit[0, 7]}"
  end
end
