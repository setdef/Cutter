# frozen_string_literal: true

module Cutter
  module Npm
    module DistTag
      def self.of(version, latest)
        # `npm install` takes `latest`, so a patch of an older line, or a
        # pre-release, mustn't get it. npm refuses a tag that it could read as
        # a range of versions, such as 1.0.
        return "beta" if version.prerelease?

        latest.above?(version) ? version.line_name.tr("/", "-") : "latest"
      end
    end
  end
end
