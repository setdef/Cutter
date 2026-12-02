# frozen_string_literal: true

require_relative "package_tag"
require_relative "project"

module Cutter
  class Package < Project
    def initialize(prefix, changelog)
      super(changelog)
      @prefix = prefix
    end

    # @dynamic prefix
    attr_reader :prefix

    def claims?(name) = name.start_with?(@prefix)

    def tag(name) = PackageTag.new(name, @prefix)

    def name = @prefix.sub(/[^[:alnum:]]+\z/, "")

    def variables = super.merge("CUTTER_TAG_PREFIX" => @prefix)
  end
end
