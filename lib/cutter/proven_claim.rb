# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "proof"
require_relative "proving_run"
require_relative "record_allowance"
require_relative "settings"
require_relative "tree_change"
require_relative "unusable_settings"
require_relative "version_allowance"

module Cutter
  class ProvenClaim
    def initialize(env, github, parent)
      @env = env
      @github = github
      @parent = parent
    end

    def verdict(cutter, timer)
      allowance = allowance(cutter)
      case allowance
      when String then Doubt.new(commit, allowance)
      else judged(allowance, timer)
      end
    end

    private

    def judged(allowance, timer)
      problem = allowance.problem || unallowed(allowance)
      problem ? Doubt.new(commit, problem) : proven(allowance, timer)
    end

    def allowance(cutter)
      file = Settings.file(@env, @github)
      case (settings = Settings.from(@env, file))
      when UnusableSettings then settings.problem
      else
        names = cutter.written_tags
        return RecordAllowance.of(settings, file, cutter.recorded_tag.to_s) unless names

        VersionAllowance.new(@github, @parent, settings.packages, names)
      end
    end

    def unallowed(allowance)
      change = TreeChange.between(@github, @parent, commit)
      return "GitHub cut short its listing of the tree of #{commit[0, 7]} or of its parent" unless change

      path = change.beyond(allowance)
      "it changes #{path}, where #{allowance.limit}" if path
    end

    def proven(allowance, timer)
      found = ProvingRun.new(@github, CallerWorkflow.file(@env), @parent).found(timer)
      case found
      when String then Doubt.new(commit, found)
      else Proof.new(commit, allowance.said, found)
      end
    end

    def commit = @env.fetch("GITHUB_SHA")
  end
end
