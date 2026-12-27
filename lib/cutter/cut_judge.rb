# frozen_string_literal: true

require_relative "cut_commit"
require_relative "tree_change"
require_relative "version_allowance"

module Cutter
  class CutJudge
    def initialize(github, base, packages)
      @github = github
      @base = base
      @packages = packages
    end

    def of(sha)
      return CutCommit.new([]) if sha == @base

      # Any job of the caller's could have left the record of the cut, so what
      # a release tags is judged by what it changes.
      shown = @github.commit(sha)
      written = shown.cutter.written_tags.to_a
      CutCommit.new(written, said(sha, shown.version_base == @base ? strayed(sha, written) : unrelated))
    end

    def self.fault(allowance, change)
      change ? allowance.strayed(change) : "GitHub cut short its listing of a tree"
    end

    private

    def said(sha, fault)
      return unless fault

      "#{sha[0, 7]} isn't #{short} with nothing but versions written into its version files: #{fault}, so Cutter " \
        "releases nothing from it"
    end

    def unrelated = "it is no version commit of Cutter's on #{short}"

    def strayed(sha, written)
      allowance = VersionAllowance.new(@github, @base, @packages, written)
      allowance.problem || CutJudge.fault(allowance, TreeChange.between(@github, @base, sha))
    end

    def short = @base[0, 7]
  end
end
