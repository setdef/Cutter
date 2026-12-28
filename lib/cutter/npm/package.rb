# frozen_string_literal: true

require_relative "dist_tag"
require_relative "tarball"

module Cutter
  module Npm
    class Package
      def self.read(path) = new(Tarball.new(path))

      def initialize(tarball)
        @tarball = tarball
        @manifest = tarball.manifest
      end

      def name = @manifest.name

      def version = @manifest.version

      def needs = @manifest.needs

      def closed = @manifest.closed

      def path = @tarball.path

      def integrity = @integrity ||= @tarball.integrity

      def to_s = "#{name} #{version}"

      def found(registry) = registry.find(name, version)

      def latest(registry) = registry.find(name, "latest")

      def known?(registry) = latest(registry).there?

      def dist_tag(version, registry) = DistTag.of(version, latest(registry))

      def lacking(names, registry)
        names.reject { registry.find(it, version).there? }.map do |other|
          "#{self} needs #{other} #{version}, which neither the artifact nor npm has: build it in the same run"
        end
      end

      def held(missing)
        absent = needs & missing
        "Cutter held back #{self}, since npm doesn't have #{absent.join(', ')}, which it needs" unless absent.empty?
      end

      def fault(version, repository)
        # npm signs where a package was built, and refuses one that states
        # another repository, or spells its name in another case.
        return "#{self} is no package of #{version}" unless self.version == version
        return closed if closed
        return if @manifest.repository == repository

        "#{self} doesn't state #{repository} as its repository, and npm takes a package from a workflow only when it " \
          "does: put https://github.com/#{repository} in the repository of its package.json"
      end
    end
  end
end
