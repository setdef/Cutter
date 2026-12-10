# frozen_string_literal: true

require_relative "tag_form"
require_relative "version"

module Cutter
  class VersionSpelling
    # Cutter reads a version file's version only when it is three numbers,
    # or a pre-release Cutter makes, such as 2.0.0-beta.1, in the file's
    # spelling: it can't tell whether any other text is higher.
    BETA = /beta\.(?<number>0|[1-9]\d*)/

    def initialize(written, read)
      @written = written
      @read = read
    end

    # Semantic Versioning's own form, as Cargo and npm write it: 2.0.0-beta.1.
    SEMVER = new(->(text) { text }, /\A(?<core>#{TagForm::NUMBERS})(?:-#{BETA})?\z/)
    # RubyGems' canonical form, which Gem::Version#to_s gives and Bundler
    # writes into Gemfile.lock: 2.0.0.pre.beta.1 (checked with RubyGems
    # 4.0.20, whose frozen install refuses 2.0.0-beta.1 in Gemfile.lock).
    RUBYGEMS = new(->(text) { text.sub("-", ".pre.") }, /\A(?<core>#{TagForm::NUMBERS})(?:\.pre\.#{BETA})?\z/)
    # PEP 440's normal form, which uv writes into pyproject.toml and uv.lock:
    # 2.0.0b1 (checked with uv 0.13.8's `uv version`).
    PEP440 = new(->(text) { text.sub(/-beta\.(\d+)\z/, 'b\1') },
                 /\A(?<core>#{TagForm::NUMBERS})(?:b(?<number>0|[1-9]\d*))?\z/)

    def spelled(version) = @written.call(version.to_s)

    def read(text)
      found = @read.match(text) or return
      core, number = found.values_at(:core, :number)
      Version.parse(number ? "#{core}-beta.#{number}" : core.to_s)
    end
  end
end
