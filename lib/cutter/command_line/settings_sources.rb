# frozen_string_literal: true

require_relative "../file_settings"
require_relative "../github/raw_text"
require_relative "../settings_file"
require_relative "../settings_text"
require_relative "disk_file"

module Cutter
  module CommandLine
    module SettingsSources
      # The name that stands for standard input, as many programs take it.
      STANDARD_INPUT = "-"

      def self.named(names, folder, input)
        names.map { it == STANDARD_INPUT ? Piped.new(input) : Named.new(it, folder) }
      end

      def self.at(root)
        File.file?(File.join(root, SettingsFile::PATH)) ? Named.new(SettingsFile::PATH, root) : None.new
      end

      class Named
        def initialize(name, folder)
          @name = name
          @folder = folder
        end

        # @dynamic name
        attr_reader :name

        def files = [@name]

        def settings = SettingsText.new(DiskFile.new(File.expand_path(@name, @folder), @name).text).settings
      end

      class Piped
        def initialize(input)
          @input = input
        end

        def name = "(standard input)"

        def files = [name]

        def settings = SettingsText.new(GitHub::RawText.new(@input.read.to_s).to_s).settings
      end

      class None
        def initialize
          # Without the file, the workflows read their inputs, whose defaults
          # are the settings a file with no keys gives.
          @settings = FileSettings.new({})
        end

        # @dynamic settings
        attr_reader :settings

        def name = SettingsFile::PATH

        def files = []
      end
    end
  end
end
