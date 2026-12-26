# frozen_string_literal: true

require_relative "branch_tip"
require_relative "hold_said"
require_relative "later_reverts"
require_relative "package_changes"

module Cutter
  class BranchHold
    def initialize(env, github, checkouts)
      @env = env
      @github = github
      @checkouts = checkouts
    end

    def of_release(project, tag)
      # Read anew for each tag, right before it is made, since a push that
      # lands until then still stops the release.
      tip = BranchTip.new(@env, @github)
      return unless tip.moved?

      said = HoldSaid.new(tip, tag)
      tip.gone? ? said.gone : said.setting || reverted(said, tip, project)
    end

    def of_version(project, tag)
      tip = BranchTip.new(@env, @github)
      reverted(HoldSaid.new(tip, tag), tip, project) if tip.moved? && !tip.gone?
    end

    private

    def reverted(said, tip, project)
      changes = PackageChanges.new(@env.settings.packages, project)
      revert, commit = LaterReverts.new(@github, tip, @checkouts).find { changes.in?(@github.changed_files(it)) }
      said.reverted(revert, commit) if revert && commit
    end
  end
end
