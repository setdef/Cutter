# frozen_string_literal: true

require "cutter/npm/listed"

class FakeVersions
  def initialize(held = {})
    # The versions a fake npm has of a package, each with the integrity of its
    # file. The last one is its `latest`.
    @held = held.dup
  end

  def add(version, integrity) = @held[version] = integrity

  def listed(version)
    stated, integrity = version == "latest" ? @held.to_a.last : @held.assoc(version)
    Cutter::Npm::Listed.new(stated ? { "version" => stated, "dist" => { "integrity" => integrity } } : {})
  end
end
