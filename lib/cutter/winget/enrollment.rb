# frozen_string_literal: true

require_relative "identifier"

module Cutter
  module WinGet
    class Enrollment
      def self.read(values)
        project = values["winget"].to_h
        new(project["account"].to_s, named({ "" => project, **entries(values["packages"].to_a) }))
      end

      def self.entries(packages) = packages.to_h { [it.fetch("prefix"), it["winget"].to_h] }

      def self.named(entries)
        entries.transform_values { it["package"] }.compact.transform_values { Identifier.new(it) }
      end

      def initialize(account, packages)
        @account = account
        @packages = packages
      end

      # @dynamic account, packages
      attr_reader :account, :packages

      def none? = @packages.empty?
    end
  end
end
