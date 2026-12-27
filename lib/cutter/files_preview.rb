# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "unpublishable"

module Cutter
  class FilesPreview
    def initialize(channel, registry, step)
      @channel = channel
      @registry = registry
      @step = step
    end

    def show(files)
      @step.summarize(lines(files.of("") { @channel.file(it) }).join("\n"))
    rescue GitHub::Error, Unpublishable
      # Nobody asked for a release, so what stops the preview is no failure.
      @step.note("Cutter can't tell what it would publish to #{@channel}: #{$ERROR_INFO}")
    end

    private

    def lines(built)
      return ["The artifact holds nothing that Cutter would publish to #{@channel}."] if built.empty?

      built.group_by(&:project).flat_map { |project, files| said(project, files) }
    end

    def said(project, files)
      held = @registry.files(project)
      files.map { line(it, held.to_a.flatten) } + (held ? [] : [@channel.unknown(project)])
    end

    def line(file, held)
      return "#{@channel} has #{file} already." if held.include?(file.name)

      fault = file.fault
      fault ? "Cutter wouldn't publish #{file}: #{fault}." : "Cutter would publish #{file} to #{@channel}."
    end
  end
end
