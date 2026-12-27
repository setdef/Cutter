# frozen_string_literal: true

require_relative "branch_file"
require_relative "bringing"

module Cutter
  class ReleasedProject
    def initialize(github, release)
      @github = github
      @release = release
    end

    def changelog = project.changelog

    def variables = project.variables

    def bring_version(checkout)
      commit = @release.tagged.commit
      # A branch that holds the released commit has its version already.
      return [] if @github.in_history?(commit, checkout.branch)

      [*raise_files(checkout), *[checkout.continue_from(commit)].compact]
    end

    def recordings(checkout)
      # A pre-release's entries wait for its major version, so only its version
      # goes to the branch.
      tag = @release.tag
      tag.prerelease? ? [Bringing.new(checkout, tag, self)] : yield(self)
    end

    private

    def project = @release.project

    def raise_files(checkout)
      version = @release.tagged.version or return []
      behind(checkout, version).each do |file|
        BranchFile.new(checkout, file.path).rewrite { file.written(it, version) }
      end
    end

    def behind(checkout, version)
      # A file that states no version Cutter reads is as a person left it.
      @release.files_at(@github, checkout).to_a.select { it.reading&.<(version) }.filter_map(&:file)
    end
  end
end
