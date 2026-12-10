# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/step_environment"
require "cutter/package_releases"
require "cutter/package_tag"
require "cutter/step"

class PackageReleasesPrereleaseTest < Minitest::Test
  BETA = Cutter::TagForm.new(versions: Cutter::TagForm::WITH_PRERELEASE)
  COMMIT = "a" * 40

  def test_records_none_of_the_pre_releases_a_run_published
    assert_includes written(%w[invoice/v2.0.0-beta.1]), "record=false"
  end

  def test_records_only_the_packages_that_released_no_pre_release
    assert_includes written(%w[invoice/v2.0.0-beta.1 receipt/v1.3.0]), "record-tag=receipt/v1.3.0\n"
  end

  def test_says_it_published_a_pre_release
    assert_includes written(%w[invoice/v2.0.0-beta.1]), "published=true"
  end

  def self.releases(names)
    Cutter::PackageReleases.new.tap do |releases|
      names.each { releases.published(Cutter::Tagged.new(Cutter::PackageTag.new(it, it[%r{\A\w+/}], BETA), COMMIT)) }
    end
  end

  private

  def written(names)
    releases = self.class.releases(names)
    StepEnvironment.open do |env|
      releases.write(Cutter::Step.new(env, StringIO.new), COMMIT)
      File.read(env.fetch("GITHUB_OUTPUT"))
    end
  end
end
