# frozen_string_literal: true

class DocCoverage
  # Level 1 also counts each method parameter that its comment doesn't name.
  OPTIONS = ["--coverage-report=1", "--quiet"].freeze

  def initialize(paths)
    @paths = paths
  end

  def complete?
    # RDoc given no files documents the current directory instead, so no files
    # is complete rather than a run of RDoc. RDoc runs in its own process
    # because its coverage report ends by calling exit.
    @paths.empty? || system(Gem.ruby, Gem.bin_path("rdoc", "rdoc"), *OPTIONS, *@paths) == true
  end
end
