# frozen_string_literal: true

require_relative "branch_names"
require_relative "prerelease"
require_relative "version"

module Cutter
  class TagForm
    # A number has no leading zero, as Semantic Versioning says. A project
    # whose changelog calls for its versions reads tags of these alone:
    # History takes the release before a commit from the project's tags, so
    # a stray tag such as v1.2.0-alpha.1 would change the version the
    # changelog calls for.
    NUMBERS = /(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2}/
    WITH_PRERELEASE = /#{NUMBERS}(?:-#{Prerelease::FORM})?/

    def initialize(mark: "v", versions: NUMBERS, branches: BranchNames.new)
      @mark = mark
      @versions = versions
      @branches = branches
    end

    # @dynamic branches
    attr_reader :branches

    def version(name, prefix) = pattern(prefix).match(name)&.[](:version)&.then { Version.parse(it) }

    def lead(prefix) = "#{prefix}#{@mark}"

    def prereleases? = false

    private

    def pattern(prefix)
      # Anchored with \A and \z, not with ^ and $, so that no line of a
      # longer name can match.
      /\A#{Regexp.escape(lead(prefix))}(?<version>#{@versions})\z/
    end
  end

  class PrereleaseForm < TagForm
    # A pre-release Cutter makes: three numbers, `-beta.`, and a number.
    VERSIONS = /#{NUMBERS}(?:-beta\.(?:0|[1-9]\d*))?/

    def initialize(mark: "v", branches: BranchNames.new)
      super(mark:, versions: VERSIONS, branches:)
    end

    def prereleases? = true
  end
end
