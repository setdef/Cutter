# frozen_string_literal: true

require_relative "version"

module Cutter
  class Tag
    # A number has no leading zero, as Semantic Versioning says. The end of a
    # name is anchored with \z here, and its start with \A where a tag builds
    # its pattern, not with $ and ^, so that no line of a longer name can match.
    VERSION = /v(?<version>(?:0|[1-9]\d*)(?:\.(?:0|[1-9]\d*)){2})\z/

    def initialize(name, prefix = "")
      @name = name
      @prefix = prefix
    end

    def version = pattern.match(@name)&.[](:version)&.then { Version.parse(it) }

    def problem
      "#{@name} is not #{form} plus a version such as #{form}0.4.0" unless version
    end

    def release_branch = version&.release_branch

    def moves_stable? = version&.stable? || false

    def off_branch = "on no branch Cutter releases from"

    def uncalled(news, called) = "#{news} calls for #{called}, not #{version}"

    def to_s = @name

    # @dynamic prefix
    attr_reader :prefix

    private

    def pattern = /\A#{Regexp.escape(prefix)}#{VERSION}/

    def form = "#{prefix}v"
  end
end
