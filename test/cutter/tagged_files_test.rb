# frozen_string_literal: true

require "test_helper"
require "cutter/tag"
require "cutter/stated_files"
require "cutter/tagged_files"
require "cutter/version_file"
require "support/fake_github"

class TaggedFilesTest < Minitest::Test
  COMMIT = "4f2a9c1#{'0' * 33}".freeze
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  PLAIN = { "path" => "VERSION", "before" => "", "after" => "" }.freeze
  README = { "path" => "README.md", "before" => 'tag: "v', "after" => '"' }.freeze
  TAG = Cutter::Tag.new("v0.4.0")

  def initialize(name)
    super
    @github = FakeGitHub.new
  end

  def test_passes_a_tag_whose_tree_states_its_version_in_every_declared_file
    assert_nil problem(%(VERSION = "0.4.0"\n), "0.4.0\n")
  end

  def test_passes_a_project_that_declares_no_file
    assert_nil Cutter::TaggedFiles.new(Cutter::StatedFiles.read(FakeGitHub.new, [], COMMIT), TAG).problem
  end

  def test_names_each_file_that_states_another_version_and_what_it_states
    assert_equal "the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb states 0.3.2, " \
                 "VERSION states 0.3.1; tag the next version on a commit whose version files state it",
                 problem(%(VERSION = "0.3.2"\n), "0.3.1\n")
  end

  def test_names_a_file_that_is_missing_or_holds_no_line_its_declaration_describes
    assert_equal "the version files at 4f2a9c1 don't all state 0.4.0: lib/invoice/version.rb has no line its " \
                 "declaration describes, VERSION is not a file, README.md is not a file; tag the next version on " \
                 "a commit whose version files state it",
                 problem("module Invoice\nend\n", nil, declared: [GEM, PLAIN, README])
  end

  private

  def problem(gem, plain, declared: [GEM, PLAIN])
    @github = FakeGitHub.new(files: { ["lib/invoice/version.rb", COMMIT] => gem, ["VERSION", COMMIT] => plain })
    Cutter::TaggedFiles.new(Cutter::StatedFiles.read(@github, Cutter::VersionFile.list(declared), COMMIT), TAG).problem
  end
end
