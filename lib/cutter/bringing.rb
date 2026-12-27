# frozen_string_literal: true

require "English"
require_relative "branch_writing"
require_relative "cutter_commit"
require_relative "push_answer"

module Cutter
  class Bringing < BranchWriting
    # What becomes of a version that didn't reach the branch.
    NEXT = "the next release writes its version there"

    class Change
      # What #write returns when the branch has the version.
      PRESENT = :present

      def initialize(checkout, project)
        @checkout = checkout
        @project = project
      end

      def write = (PRESENT if @project.bring_version(@checkout).empty?)

      def source = "the version-files setting"
    end

    def initialize(checkout, tag, project)
      super(checkout, tag, Change.new(checkout, project), CutterCommit.version([tag]))
    end

    def problem
      case (result = tries.result)
      when PushAnswer::RACED then "#{branch} moved under every try to write #{tag} into the version files; #{NEXT}"
      when PushAnswer::FAILED then "git push failed; #{NEXT}"
      when String then result
      end
    rescue Unfetched
      "#{$ERROR_INFO}; #{NEXT}"
    end

    def later?
      # Only a refusal needs a person.
      [PushAnswer::RACED, PushAnswer::FAILED, nil].include?(tries.last)
    end

    def doubt = []

    def unchanged
      "#{branch} states the version of #{tag} already, so Cutter made no commit and started no workflow there."
    end

    def made = "Wrote #{tag} into the version files on #{branch} in #{commit}"

    def stands = "#{tag} is in the version files on #{branch} in #{short}"
  end
end
