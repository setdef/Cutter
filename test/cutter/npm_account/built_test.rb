# frozen_string_literal: true

require "test_helper"
require "cutter/npm_account/selection"
require "support/artifact_folder"
require "support/npm_tarball"

class NpmAccountBuiltTest < Minitest::Test
  # A project whose files name these packages.
  Project = Data.define(:root, :named) do
    def names?(package) = named.include?(package)
  end
  PACKAGE = ->(name, version, **more) { NpmTarball.of({ name:, version:, **more }) }
  APP = { "dist/alibi-1.2.0.tgz" => PACKAGE.call("alibi", "1.2.0", optionalDependencies: { "alibi-x64" => "1.2.0" }),
          "dist/alibi-x64-1.2.0.tgz" => PACKAGE.call("alibi-x64", "1.2.0") }.freeze

  # The app beside a package of an earlier name.
  OLD = ->(version) { APP.merge("dist/old-#{version}.tgz" => PACKAGE.call("old", version)) }

  def test_takes_the_main_package_and_its_platforms_and_says_from_where
    chosen = chosen(APP)

    assert_equal [%w[alibi-x64 alibi], "The packages are those of dist/alibi-1.2.0.tgz."],
                 [chosen.names, chosen.note]
  end

  def test_takes_none_of_an_earlier_build
    assert_equal %w[alibi-x64 alibi], chosen(OLD.call("1.1.0")).names
  end

  def test_stops_at_packages_that_dont_go_together
    assert_match(/\Adist holds packages that don't go together: alibi 1\.2\.0, old 1\.2\.0; /,
                 refusal(OLD.call("1.2.0")))
  end

  def test_stops_at_a_name_that_the_project_no_longer_has
    assert_match(/\Adist holds alibi 1\.2\.0, and no file of the project has that name any more; /,
                 refusal(APP, named: ["alibi-app"]))
  end

  def test_says_to_build_or_to_give_a_name_when_there_is_nothing
    assert_equal Cutter::NpmAccount::Built::NONE, refusal({ "README.md" => "" })
  end

  private

  def chosen(files, named: ["alibi"])
    ArtifactFolder.open(files) { Cutter::NpmAccount::Selection.new([], Project.new(it, named)).chosen }
  end

  def refusal(files, **) = assert_raises(Cutter::CommandLine::Refusal) { chosen(files, **) }.message
end
