# frozen_string_literal: true

require "digest"
require_relative "../version_spelling"

module Cutter
  module PyPI
    class Wheel
      # The parts of a wheel's file name: its project, its version, a build
      # number, if any, and its tags, the last of which gives its platforms.
      FORM = /\A(?<project>[A-Za-z0-9._]+)-(?<version>[^-]+)(?:-\d[^-]*)?-[^-]+-[^-]+-(?<platforms>[^-]+)\.whl\z/

      # A name that PyPI takes for a project.
      PROJECT = /\A[A-Za-z0-9](?:[A-Za-z0-9._-]*[A-Za-z0-9])?\z/

      # What `bdist_wheel` calls a computer's own Linux. PyPI takes a wheel for
      # one only where no manylinux version covers the processor.
      BARE_LINUX = /\Alinux_(?!armv[67]l\z)/

      def self.normal(name) = name.gsub(/[-_.]+/, "-").downcase

      # @dynamic path
      attr_reader :path

      def initialize(path)
        @path = path
        @parts = FORM.match(to_s)&.named_captures || {}
      end

      def name = File.basename(@path)

      def to_s = name

      def project = Wheel.normal(stated("project"))

      def size = File.size(@path)

      def integrity = @integrity ||= Digest::SHA256.file(@path).hexdigest

      def misfit(released) = fault || (stray(released) unless of?(released))

      def fault
        return "#{self} has no name that a wheel can have" if @parts.empty?

        misnamed || foreign
      end

      private

      def of?(released) = VersionSpelling::PEP440.spelled(released) == stated("version")

      def stray(released) = "#{self} is no wheel of #{released}"

      def stated(part) = @parts.fetch(part, "").to_s

      def misnamed
        wanted = project.tr("-", "_")
        "PyPI takes #{self} only when its name starts with #{wanted}" unless stated("project") == wanted
      end

      def foreign
        platform = stated("platforms").split(".").grep(BARE_LINUX).first
        "#{self} is for #{platform}, which PyPI takes no wheel for: build it for manylinux or musllinux" if platform
      end
    end
  end
end
