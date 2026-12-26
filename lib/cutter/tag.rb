# frozen_string_literal: true

require_relative "tag_form"
require_relative "version"

module Cutter
  class Tag
    # The end of a name is anchored with \z, not with $, so that no line of a
    # longer name can match.
    VERSION = /v(?<version>#{TagForm::NUMBERS})\z/

    def initialize(name, prefix = "", form = TagForm.new)
      @name = name
      @prefix = prefix
      @form = form
    end

    def version = @form.version(@name, prefix)

    def problem
      "#{@name} is not #{described} such as #{lead}0.4.0" unless version
    end

    def branches = @form.branches

    def release_branch = version&.release_branch

    def release_branches = [branches.trunk, release_branch].compact

    def moves_stable? = version&.stable? || false

    def prerelease? = version&.prerelease? || false

    def latest?(tags)
      version&.then { !it.prerelease? && !tags.released_above?(it) } || false
    end

    def off_branch = "on no branch Cutter releases from"

    def uncalled(news, called) = "#{news} calls for #{called}, not #{version}"

    def to_s = @name

    # @dynamic prefix
    attr_reader :prefix

    private

    def lead = @form.lead(prefix)

    def described = lead.empty? ? "a version" : "#{lead} plus a version"
  end
end
