# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/selection"
require "support/artifact_folder"
require "support/npm_tarball"

class NpmAccountSelectionTest < Minitest::Test
  Project = Data.define(:root) do
    def path(word) = File.join(root, word)
  end
  MAIN = { name: "@acme/invoice", version: "0.4.0",
           optionalDependencies: { "@acme/invoice-linux-x64" => "0.4.0" } }.freeze

  NAMES = lambda do |words, files = {}|
    ArtifactFolder.open(files.merge("README.md" => "")) do |folder|
      Cutter::NpmAccount::Selection.new(words, Project.new(folder)).chosen.names
    end
  end

  def test_takes_a_name_as_it_is
    assert_equal(%w[@acme/invoice alibi], NAMES.call(%w[@acme/invoice alibi]))
  end

  def test_takes_a_main_packages_platforms_from_its_file
    assert_equal(%w[@acme/invoice-linux-x64 @acme/invoice],
                 NAMES.call(["main.tgz"], { "main.tgz" => NpmTarball.of(MAIN) }))
  end

  def test_takes_the_package_json_at_the_root
    assert_equal(["invoice"],
                 NAMES.call([], { "package.json" => '{"name":"invoice","version":"1.0.0"}' }))
  end

  def test_passes_over_a_private_package_json
    assert_equal Cutter::NpmAccount::Built::NONE, refusal([], { "package.json" => '{"private":true}' })
  end

  def test_refuses_what_names_no_package
    assert_equal ['"Invoice" is no name of an npm package', "main.tgz is no gzipped tar", "package.json is no JSON"],
                 [refusal(["Invoice"]), refusal(["main.tgz"], { "main.tgz" => "x" }),
                  refusal([], { "package.json" => "{" })]
  end

  def test_refuses_a_package_that_npm_shows_only_to_some_accounts
    closed = NpmTarball.of(MAIN.merge(publishConfig: { access: "restricted" }))

    assert_match(%r{\A@acme/invoice has the access restricted in its publishConfig, },
                 refusal(["main.tgz"], { "main.tgz" => closed }))
  end

  private

  def refusal(...) = assert_raises(Cutter::CommandLine::Refusal) { NAMES.call(...) }.message
end
