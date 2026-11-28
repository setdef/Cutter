# frozen_string_literal: true

require "support/artifact_folder"

class DecoyGems
  # A gem installed in a folder of its own, as `bundle install` leaves it where
  # GEM_HOME or GEM_PATH names that folder.
  NAME = "decoy"
  REQUIRE = "require #{NAME.inspect}".freeze
  FILES = {
    "specifications/#{NAME}-1.0.gemspec" => <<~SPEC,
      Gem::Specification.new do |spec|
        spec.name = #{NAME.inspect}
        spec.version = "1.0"
        spec.summary = "A gem outside the standard library"
        spec.authors = ["Cutter"]
      end
    SPEC
    "gems/#{NAME}-1.0/lib/#{NAME}.rb" => "# frozen_string_literal: true\n"
  }.freeze

  def self.open(&) = ArtifactFolder.open(FILES) { |folder| yield new(folder) }

  def initialize(folder)
    @folder = folder
  end

  def variables = { "GEM_HOME" => @folder, "GEM_PATH" => @folder }
end
