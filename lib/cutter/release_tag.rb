# frozen_string_literal: true

require_relative "unknown_release"
require_relative "version"

module Cutter
  module ReleaseTag
    # A tag Cutter releases: a package's tag prefix, if any, `v`, if any,
    # and three numbers, with a pre-release's part, such as `-beta.1`, if
    # any. Nothing else may reach the path of a request to
    # GitHub. The prefix's last part is matched lazily, so that it takes no
    # digit of the version.
    VERSION = /\d+\.\d+\.\d+(?:-beta\.\d+)?/
    FORM = %r{\A(?:[A-Za-z0-9_@-][A-Za-z0-9._@-]*/)*(?:[A-Za-z0-9_@-][A-Za-z0-9._@-]*?)??v?(#{VERSION})\z}

    def self.find(tag) = tag[FORM, 1]&.then { Version.parse(it) }

    def self.version(tag) = find(tag) || raise(UnknownRelease, "#{tag.inspect} is no tag that Cutter releases")
  end
end
