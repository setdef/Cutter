# frozen_string_literal: true

require "test_helper"
require "cutter/built_files"
require "cutter/files_preview"
require "cutter/rubygems/channel"
require "support/artifact_step_test_case"
require "support/built_gem_file"

class RubyGemsPreviewTest < ArtifactStepTestCase
  Catalog = Data.define(:held) do
    def files(gem) = held[gem]
  end
  INVOICE = "invoice-1.2.0.gem"
  LINUX = "invoice-1.2.0-x86_64-linux.gem"
  GEM = BuiltGemFile.of("invoice", "1.2.0").freeze

  def initialize(name)
    super
    @artifact = ->(folder) { Cutter::BuiltFiles.new("gems", folder, ".gem") }
  end

  def test_says_which_gems_it_would_publish_and_which_rubygems_has
    built(INVOICE => GEM, "linux/#{LINUX}" => GEM, "notes.txt" => "")

    assert_equal ["RubyGems.org has #{INVOICE} already.", "Cutter would publish #{LINUX} to RubyGems.org."],
                 preview("invoice" => [INVOICE]).sort.reverse
  end

  def test_gives_the_command_for_a_gem_that_rubygems_doesnt_have
    built(INVOICE => GEM)

    assert_equal "RubyGems.org doesn't have invoice yet. Once GitHub has a release with it, run " \
                 "`cutter connect rubygems invoice`, which publishes it.", preview({}).last
  end

  def test_says_what_keeps_it_from_telling
    { "text" => "is no gem that RubyGems can read",
      BuiltGemFile.of("../invoice", "1.2.0") => "states a name that no gem can have" }.each do |bytes, problem|
      built("a.gem" => bytes)

      assert_equal ["Cutter can't tell what it would publish to RubyGems.org: a.gem #{problem}"], preview({})
    end
  end

  private

  def preview(held)
    summarized { |files, step| Cutter::FilesPreview.new(Cutter::RubyGems::Channel, Catalog.new(held), step).show(files) }
      .last.lines(chomp: true)
  end
end
