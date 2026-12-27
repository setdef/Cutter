# frozen_string_literal: true

require "support/fake_versions"

class FakeNpm
  def initialize(held: {}, trusted: [], refusals: {})
    # The packages a fake npm has, each a map of its versions to their
    # integrity; those it lets the workflow publish; and what it says to a
    # publish it refuses, by the package's name.
    @held = Hash.new { |all, name| all[name] = FakeVersions.new }.merge(held.transform_values { FakeVersions.new(it) })
    @trusted = trusted
    @refusals = refusals
    @published = []
  end

  attr_reader :published

  def host = "registry.example.com"

  def for(audience)
    # Stands in for GitHub's ID tokens, each of which is for one audience.
    "id for #{audience}"
  end

  def find(name, version) = @held[name].listed(version)

  def token(name, _id_token)
    yield "token of #{name}" if @trusted.include?(name)
  end

  def publish(package, tag)
    @published << "#{package} #{tag}"
    @refusals.fetch(package.name) do |name|
      @held[name].add(package.version, package.integrity)
      nil
    end
  end
end
