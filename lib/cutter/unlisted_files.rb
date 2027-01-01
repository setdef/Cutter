# frozen_string_literal: true

require_relative "gem_file"
require_relative "github/error"
require_relative "rubygems/refusal"

module Cutter
  class UnlistedFiles
    def initialize(catalog, step)
      @catalog = catalog
      @step = step
    end

    def of(gem)
      # Only a file of the release's version can be left out.
      gem.named? ? unlisted(gem) : gem
    rescue GitHub::Error, RubyGems::Refusal
      # Without the list, RubyGems.org's answer to each push tells.
      gem
    end

    private

    def unlisted(gem)
      # RubyGems.org counts a push of a file it has toward its limits.
      rest = gem.without(@catalog.files(gem.name).to_a)
      (gem.files - rest.files).each { @step.notice(GemFile.had(it)) }
      rest
    end
  end
end
