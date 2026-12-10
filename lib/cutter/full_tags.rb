# frozen_string_literal: true

require_relative "project_tags"

module Cutter
  class FullTags < ProjectTags
    private

    def by_version = super.reject { |version, _| version.prerelease? }
  end
end
