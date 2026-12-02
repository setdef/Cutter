# frozen_string_literal: true

require_relative "tag"

module Cutter
  class PackageTag < Tag
    def initialize(name, prefix)
      super(name)
      @prefix = prefix
    end

    private

    def pattern = /\A#{Regexp.escape(@prefix)}#{VERSION}/

    def form = "#{@prefix}v"
  end
end
