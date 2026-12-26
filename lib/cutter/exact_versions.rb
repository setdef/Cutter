# frozen_string_literal: true

module Cutter
  class ExactVersions
    def initialize(versions)
      @versions = versions
    end

    NONE = new([]).freeze

    def include?(version) = version ? @versions.any?(version) : false
  end
end
