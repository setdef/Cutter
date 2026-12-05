# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckVersionFileNamesTest < Minitest::Test
  LOCK = { "path" => "Cargo.lock", "kind" => "Cargo.lock", "name" => "invoice" }.freeze
  GEM = { "path" => "lib/invoice/version.rb", "kind" => "version.rb" }.freeze
  CARGO = { "path" => "Cargo.toml", "below" => "[package]", "before" => 'version = "', "after" => '"' }.freeze

  def initialize(name)
    super
    # A file whose only setting is the files of one project.
    @document = {}
  end

  def test_reads_a_lockfile_by_its_kind_and_the_name_of_the_package_it_locks
    assert_nil problem(LOCK, { "path" => "package-lock.json", "kind" => "package-lock.json" })
  end

  def test_refuses_a_lockfile_without_the_name_of_the_package_it_locks
    assert_equal "version-files[0] has the kind Cargo.lock and no name: give the name of the package it locks",
                 problem(LOCK.except("name"))
  end

  def test_refuses_a_name_beside_a_kind_that_takes_none
    assert_equal "version-files[0].name is for a kind whose lines name the package: Gemfile.lock, Cargo.lock, or " \
                 "uv.lock", problem(GEM.merge("name" => "invoice"))
  end

  def test_refuses_a_name_beside_a_line_of_its_own
    assert_equal "version-files[0].name is for a kind whose lines name the package: Gemfile.lock, Cargo.lock, or " \
                 "uv.lock", problem(CARGO.merge("name" => "invoice"))
  end

  def test_refuses_an_empty_name_or_one_with_a_line_break
    assert_equal ["version-files[0].name is empty", "version-files[0].name holds a line break"],
                 [problem(LOCK.merge("name" => "")), problem(LOCK.merge("name" => "a\nb"))]
  end

  private

  def problem(*files) = Cutter::SettingsCheck.problem(@document.merge("version-files" => files))&.to_s
end
