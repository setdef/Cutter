# frozen_string_literal: true

require "test_helper"
require "cutter/pypi_account/selection"
require "support/artifact_folder"

class PyPIAccountSelectionTest < Minitest::Test
  # A clone in the folder `root`, whose files have the names in `named`.
  Project = Data.define(:root, :named) do
    def names?(word) = named.include?(word)
  end
  LINUX = "py3-none-manylinux_2_28_x86_64.whl"

  def initialize(name)
    super
    @named = %w[alibi acme_app]
  end

  def test_takes_names_and_wheels_as_pypi_compares_them
    assert_equal %w[acme-app alibi], names(["Acme.App", "dist/alibi-1.0.0-#{LINUX}", "acme_app"])
  end

  def test_takes_the_name_in_pyproject_toml
    assert_equal ["acme-invoice"], names([], "pyproject.toml" => "[project]\nname = \"Acme_Invoice\"\n")
  end

  def test_takes_the_wheels_in_dist_whose_project_the_files_still_name
    built = %w[alibi acme_app retired].to_h { ["dist/#{it}-1.0.0-#{LINUX}", ""] }

    assert_equal %w[acme-app alibi], names([], built.merge("pyproject.toml" => "[tool.ruff]\n", "dist/a.whl" => ""))
  end

  def test_says_what_to_do_when_the_clone_names_no_project
    assert_equal Cutter::PyPIAccount::Selection::NONE, refusal([])
  end

  def test_refuses_what_names_no_project
    assert_equal ['"in voice" is no name of a PyPI project', "a.whl has no name that a wheel can have"],
                 [refusal(["in voice"]), refusal(["a.whl"])]
  end

  private

  def names(words, files = {})
    ArtifactFolder.open({ "README.md" => "", **files }) do |folder|
      return Cutter::PyPIAccount::Selection.new(words, Project.new(folder, @named)).names
    end
  end

  def refusal(words) = assert_raises(Cutter::CommandLine::Refusal) { names(words) }.message
end
