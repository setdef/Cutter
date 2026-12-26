# frozen_string_literal: true

require_relative "checkout"
require_relative "version_rewrite"

module Cutter
  class VersionAuthors
    EMAIL = Checkout::IDENTITY.fetch("GIT_AUTHOR_EMAIL")

    def initialize(past)
      @past = past
      @ours = {}
    end

    def ours?(commit)
      # Anybody can write the subject and the author, and amend the commit, so
      # it is Cutter's only when it changes nothing but versions, to its own.
      @ours.fetch(commit.sha) do |sha|
        @ours[sha] = commit.email == EMAIL && VersionRewrite.new(@past, commit).exact?
      end
    end

    def tags = @past.commits_by(EMAIL).select { ours?(it) }.flat_map(&:tags)
  end
end
