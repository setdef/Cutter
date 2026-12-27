# frozen_string_literal: true

require "test_helper"
require "cutter/npm/manifest"

class NpmManifestRepositoryTest < Minitest::Test
  HERE = ["https://github.com/acme/invoice", "git+https://github.com/acme/invoice.git", "github:acme/invoice",
          "acme/invoice", "git@github.com:acme/invoice.git", "git://github.com/acme/invoice.git#trunk",
          { "type" => "git", "url" => "git+ssh://git@github.com/acme/invoice.git" }].freeze
  ELSEWHERE = [nil, "", 3, {}, "https://example.com/acme/invoice", "gitlab:acme/invoice"].freeze
  REPOSITORY = lambda do |stated|
    Cutter::Npm::Manifest.new({ "name" => "invoice", "version" => "0.4.0", "repository" => stated }).repository
  end

  def test_reads_the_repository_in_each_form_that_npm_takes
    HERE.each { assert_equal "acme/invoice", REPOSITORY.call(it), it.inspect }
  end

  def test_has_no_repository_when_it_states_none_on_github
    ELSEWHERE.each { assert_nil REPOSITORY.call(it), it.inspect }
  end
end
